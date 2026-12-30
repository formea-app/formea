import 'dart:math';

import 'package:test/test.dart';

import 'gen.dart';
import 'support.dart';

Document cloneOf(Document d) => Document.fromNodes(d.toNodeList());

void expectChangeSetMatches(
  ChangeSet cs,
  Map<NodeId, Node> before,
  Document d,
) {
  final after = nodesOf(d);
  final created = after.keys.where((k) => !before.containsKey(k)).toSet();
  final deleted = before.keys.where((k) => !after.containsKey(k)).toSet();
  final updated = {
    for (final k in after.keys)
      if (before.containsKey(k) && before[k] != after[k]) k,
  };
  expect(cs.created.keys.toSet(), created, reason: 'created');
  expect(cs.deleted.keys.toSet(), deleted, reason: 'deleted');
  expect(cs.updated.keys.toSet(), updated, reason: 'updated');
  for (final k in created) {
    expect(cs.created[k], after[k]);
  }
  for (final k in deleted) {
    expect(cs.deleted[k], before[k]);
  }
  for (final k in updated) {
    final c = cs.updated[k]!;
    expect(c.before, before[k]);
    expect(c.after, after[k]);
    final keys = {...before[k]!.props.keys, ...after[k]!.props.keys}
        .where(
          (key) => !jsonEquals(before[k]!.props[key], after[k]!.props[key]),
        )
        .toSet();
    expect(c.keys, keys, reason: 'keys of ${k.value}');
  }
}

void main() {
  group('strict application (seeded)', () {
    for (final seed in [1, 2, 3, 4]) {
      test(
        'seed $seed: atomicity, net change sets, inverse and re-inverse',
        () {
          final random = Random(seed);
          final gen = OpGen(random);
          final d = Document.blank(ids: SequentialIdGenerator());
          var emitted = 0;
          d.changes.listen((_) => emitted++);
          var applied = 0, rejected = 0;
          for (var iter = 0; iter < 250; iter++) {
            final scratch = cloneOf(d);
            final ops = <Op>[];
            final n = 1 + random.nextInt(6);
            for (var k = 0; k < n && scratch.nodeCount < 90; k++) {
              final candidate = gen.next(scratch);
              if (candidate.isEmpty) continue;
              try {
                scratch.apply(Transaction(candidate));
                ops.addAll(candidate);
              } on DocumentError {}
            }
            final fail = gen.chance(25);
            if (fail) {
              ops.insert(random.nextInt(ops.length + 1), gen.invalid(d));
            }
            if (ops.isEmpty) continue;

            final before = nodesOf(d);
            final rev = d.revision;
            final kidsBefore = {
              for (final id in before.keys) id: d.childrenOf(id),
            };
            final kidsCopy = {
              for (final e in kidsBefore.entries) e.key: [...e.value],
            };
            final emittedBefore = emitted;
            ChangeSet cs;
            try {
              cs = d.apply(Transaction(ops));
            } on DocumentError {
              rejected++;
              expectSameNodes(d, before, reason: 'after a rejected tx');
              expect(d.revision, rev);
              expect(emitted, emittedBefore);
              expectConsistent(d, reason: 'after a rejected tx');
              continue;
            } finally {
              for (final e in kidsBefore.entries) {
                expect(e.value, kidsCopy[e.key], reason: 'snapshot mutated');
              }
            }
            applied++;
            expectConsistent(d, reason: 'iter $iter');
            final order = d.toNodeList();
            final index = {
              for (var i = 0; i < order.length; i++) order[i].id: i,
            };
            final onPages = [
              for (final n in order)
                if (d.isAttached(n.id) && d.pageOf(n.id) != null) n,
            ];
            for (var k = 0; k < 20 && onPages.length > 1; k++) {
              final a = gen.pick(onPages), b = gen.pick(onPages);
              if (d.pageOf(a.id) != d.pageOf(b.id)) continue;
              expect(
                d.compareZ(a.id, b.id).sign,
                (index[a.id]! - index[b.id]!).sign,
                reason: 'compareZ ${a.id.value} ${b.id.value}',
              );
            }
            expectChangeSetMatches(cs, before, d);
            expect(emitted, emittedBefore + (cs.isEmpty ? 0 : 1));
            expect(d.revision, rev + (cs.isEmpty ? 0 : 1));
            if (!fail) {
              expectSameNodes(d, nodesOf(scratch), reason: 'vs scratch');
            }
            if (cs.isEmpty) continue;

            final after = nodesOf(d);
            final undo = d.apply(
              Transaction(cs.inverse, origin: TxOrigin.history),
            );
            expectSameNodes(d, before, reason: 'inverse, iter $iter');
            expectConsistent(d, reason: 'after inverse');
            d.apply(Transaction(undo.inverse, origin: TxOrigin.history));
            expectSameNodes(d, after, reason: 're-inverse, iter $iter');
            expectConsistent(d, reason: 'after re-inverse');
          }
          expect(applied, greaterThan(100));
          expect(rejected, greaterThan(10));
        },
      );
    }
  });

  group('lenient application (seeded garbage)', () {
    for (final seed in [11, 12, 13]) {
      test('seed $seed: never throws, stays consistent, round-trips', () {
        final random = Random(seed);
        final gen = OpGen(random);
        final d = Document.blank(ids: SequentialIdGenerator(prefix: 'b'));
        for (var iter = 0; iter < 300; iter++) {
          final ops = [
            for (var k = 0; k < 1 + random.nextInt(6); k++)
              if (d.nodeCount < 120) gen.garbage(d),
          ];
          final origin = random.nextBool() ? TxOrigin.remote : TxOrigin.load;
          final before = nodesOf(d);
          final cs = d.apply(Transaction(ops, origin: origin));
          expectConsistent(d, reason: 'iter $iter $ops');
          expectChangeSetMatches(cs, before, d);
          expect(d.pages, isNotEmpty);
          for (final n in d.allNodes) {
            if (n is DocNode) expect(n.id, NodeId.root);
          }
          final loaded = Document.fromNodes(d.toNodeList());
          expectSameNodes(loaded, nodesOf(d), reason: 'round trip $iter');
          expect(
            loaded.toNodeList().map((n) => n.id).toList(),
            d.toNodeList().map((n) => n.id).toList(),
            reason: 'toNodeList order $iter',
          );
          final excluded = ops.any((op) => op is DeleteOp);
          if (!excluded) {
            final snap = nodesOf(d);
            final again = d.apply(Transaction(ops, origin: TxOrigin.remote));
            expect(again.isEmpty, isTrue, reason: 'redelivery $iter: $ops');
            expectSameNodes(d, snap);
          }
        }
      });
    }

    test('a lenient-garbage document still accepts strict edits and undoes '
        'them exactly', () {
      final random = Random(21);
      final gen = OpGen(random);
      final d = Document.blank(ids: SequentialIdGenerator(prefix: 'c'));
      for (var i = 0; i < 150; i++) {
        d.apply(Transaction([gen.garbage(d)], origin: TxOrigin.remote));
      }
      var undone = 0;
      for (var i = 0; i < 200; i++) {
        final ops = gen.next(d);
        if (ops.isEmpty) continue;
        final before = nodesOf(d);
        ChangeSet cs;
        try {
          cs = d.apply(Transaction(ops));
        } on DocumentError {
          expectSameNodes(d, before);
          continue;
        }
        if (cs.isEmpty) continue;
        final after = nodesOf(d);
        try {
          d.apply(Transaction(cs.inverse, origin: TxOrigin.history));
        } on DocumentError {
          expectSameNodes(d, after);
          continue;
        }
        undone++;
        expectSameNodes(d, before, reason: 'inverse on a lenient doc, $i');
        d.apply(Transaction(ops));
        expectConsistent(d);
      }
      expect(undone, greaterThan(50));
    });
  });

  group('History (seeded model check)', () {
    for (final seed in [31, 32, 33]) {
      test('seed $seed: merges, groups, undo and redo follow the model', () {
        final random = Random(seed);
        final gen = OpGen(random, prefix: 'h');
        final d = Document.blank(ids: SequentialIdGenerator());
        final h = History(d, limit: 100000);
        final undoModel = <Map<NodeId, Node>>[];
        final redoModel = <Map<NodeId, Node>>[];
        String? openKey;
        var open = false;

        void localTx({String? key}) {
          final ops = gen.next(d);
          if (ops.isEmpty) return;
          final before = nodesOf(d);
          ChangeSet cs;
          try {
            cs = d.apply(Transaction(ops, mergeKey: key));
          } on DocumentError {
            return;
          }
          if (cs.isEmpty) return;
          redoModel.clear();
          if (open && key != null && key == openKey) return;
          undoModel.add(before);
          openKey = key;
          open = key != null;
        }

        void dragFrames() {
          final ds = gen.drawables(d);
          if (ds.isEmpty) return;
          final targets = {for (var i = 0; i < 3; i++) gen.pick(ds).id};
          final key = 'drag${random.nextInt(3)}';
          final frames = 1 + random.nextInt(8);
          for (var f = 0; f < frames; f++) {
            final before = nodesOf(d);
            final cs = d.apply(
              Transaction(
                [
                  for (final t in targets)
                    UpdateOp(t, {
                      K.x: random.nextInt(300),
                      if (gen.chance(30)) K.y: random.nextInt(300),
                      if (gen.chance(10)) K.name: null,
                    }),
                ],
                mergeKey: key,
                interim: f < frames - 1,
              ),
            );
            if (cs.isEmpty) continue;
            redoModel.clear();
            if (open && key == openKey) continue;
            undoModel.add(before);
            openKey = key;
            open = true;
          }
        }

        for (var iter = 0; iter < 400; iter++) {
          final roll = random.nextInt(100);
          if (roll < 35) {
            localTx(key: gen.chance(40) ? gen.pick(['k1', 'k2']) : null);
          } else if (roll < 50) {
            dragFrames();
          } else if (roll < 58) {
            final before = nodesOf(d);
            var recorded = false;
            h.group('g', () {
              for (var i = 0; i < 1 + random.nextInt(4); i++) {
                final ops = gen.next(d);
                if (ops.isEmpty) continue;
                try {
                  final cs = d.apply(Transaction(ops, mergeKey: 'inGroup'));
                  if (!cs.isEmpty) recorded = true;
                } on DocumentError {}
              }
            });
            if (recorded) {
              redoModel.clear();
              undoModel.add(before);
            }
            open = false;
          } else if (roll < 82) {
            final before = nodesOf(d);
            final did = h.undo();
            expect(did, undoModel.isNotEmpty, reason: 'canUndo at $iter');
            if (did) {
              expectSameNodes(d, undoModel.removeLast(), reason: 'undo $iter');
              if (!_same(before, nodesOf(d))) redoModel.add(before);
            }
            open = false;
          } else {
            final before = nodesOf(d);
            final did = h.redo();
            expect(did, redoModel.isNotEmpty, reason: 'canRedo at $iter');
            if (did) {
              expectSameNodes(d, redoModel.removeLast(), reason: 'redo $iter');
              undoModel.add(before);
            }
            open = false;
          }
          expect(h.canUndo, undoModel.isNotEmpty, reason: 'iter $iter');
          expect(h.canRedo, redoModel.isNotEmpty, reason: 'iter $iter');
          expectConsistent(d, reason: 'history iter $iter');
        }
        while (h.undo()) {}
        expect(d.nodeCount, 3);
      });
    }

    test('undo and redo of local steps never touch a remote user\'s '
        'disjoint content', () {
      final random = Random(41);
      final mine = OpGen(random, prefix: 'm');
      final theirs = OpGen(random, prefix: 't');
      final d = Document.blank(ids: SequentialIdGenerator());
      final h = History(d);
      d.apply(
        Transaction([
          CreateOp(
            const NodeId('tp'),
            NodeKind.page,
            Props({K.parent: 'root', K.order: 'z'}),
          ),
          CreateOp(
            const NodeId('tl'),
            NodeKind.layer,
            Props({K.parent: 'tp', K.order: 'V'}),
          ),
        ], origin: TxOrigin.remote),
      );
      Set<NodeId> remoteIds() => {
        for (final n in d.descendantsOf(const NodeId('tp'), includeSelf: true))
          n.id,
      };
      for (var iter = 0; iter < 300; iter++) {
        mine.exclude
          ..clear()
          ..addAll(remoteIds());
        theirs.exclude
          ..clear()
          ..addAll(d.allNodes.map((n) => n.id).toSet().difference(remoteIds()));
        final roll = random.nextInt(100);
        if (roll < 40) {
          final ops = mine.next(d);
          try {
            if (ops.isNotEmpty) d.apply(Transaction(ops));
          } on DocumentError {}
        } else if (roll < 65) {
          final ops = theirs.next(d);
          if (ops.isNotEmpty) {
            d.apply(Transaction(ops, origin: TxOrigin.remote));
          }
        } else {
          final remoteBefore = {for (final id in remoteIds()) id: d.node(id)!};
          if (random.nextBool()) {
            h.undo();
          } else {
            h.redo();
          }
          final remoteAfter = {for (final id in remoteIds()) id: d.node(id)!};
          expect(remoteAfter, remoteBefore, reason: 'iter $iter');
        }
        expectConsistent(d, reason: 'iter $iter');
      }
    });
  });
}

bool _same(Map<NodeId, Node> a, Map<NodeId, Node> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}
