import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

double xOf(Document d, String id) => d.nodeAs<ShapeNode>(NodeId(id))!.x;

void main() {
  late Document d;
  late History h;

  setUp(() {
    d = blank();
    h = History(d);
  });

  tearDown(() => h.dispose());

  test('records local steps with labels; undo/redo', () {
    var notified = 0;
    h.changed.listen((_) => notified++);
    expect(h.canUndo, isFalse);
    expect(h.undo(), isFalse);
    expect(h.redo(), isFalse);
    local(d, [shape('a')], label: 'add');
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 5}),
    ], label: 'move');
    expect(h.undoLabel, 'move');
    expect(h.undo(), isTrue);
    expect(xOf(d, 'a'), 0);
    expect(h.undoLabel, 'add');
    expect(h.redoLabel, 'move');
    expect(h.undo(), isTrue);
    expect(d.contains(const NodeId('a')), isFalse);
    expect(h.canUndo, isFalse);
    expect(h.redo(), isTrue);
    expect(h.redo(), isTrue);
    expect(xOf(d, 'a'), 5);
    expect(h.canRedo, isFalse);
    expect(notified, 6);
  });

  test('consecutive transactions with the same mergeKey merge', () {
    local(d, [shape('a'), shape('b', order: 'W')], label: 'add');
    for (var i = 1; i <= 60; i++) {
      local(
        d,
        [
          UpdateOp(const NodeId('a'), {K.x: i}),
          UpdateOp(const NodeId('b'), {K.x: -i}),
        ],
        mergeKey: 'drag',
        label: 'move',
      );
    }
    expect(h.undoLabel, 'move');
    h.undo();
    expect(xOf(d, 'a'), 0);
    expect(xOf(d, 'b'), 0);
    expect(h.undoLabel, 'add');
    h.redo();
    expect(xOf(d, 'a'), 60);
    expect(xOf(d, 'b'), -60);
  });

  test('merging also works across structural transactions', () {
    local(d, [
      shape('a'),
      create('g', NodeKind.group, parent: layer1, order: 'W'),
    ]);
    final before = snapshot(d);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 1}),
    ], mergeKey: 'k');
    local(d, [
      UpdateOp(const NodeId('a'), {K.parent: 'g'}),
    ], mergeKey: 'k');
    local(d, [shape('c', parent: const NodeId('g'))], mergeKey: 'k');
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 2}),
    ], mergeKey: 'k');
    h.undo();
    expectNodes(d, before);
  });

  test('a different or null key, undo and redo close the step', () {
    local(d, [shape('a')]);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 1}),
    ], mergeKey: 'k');
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 2}),
    ], mergeKey: 'other');
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 3}),
    ], mergeKey: 'other');
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 4}),
    ]);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 5}),
    ]);
    h.undo();
    expect(xOf(d, 'a'), 4);
    h.undo();
    expect(xOf(d, 'a'), 3);
    h.undo();
    expect(xOf(d, 'a'), 1);
    h.redo();
    expect(xOf(d, 'a'), 3);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 9}),
    ], mergeKey: 'other');
    h.undo();
    expect(xOf(d, 'a'), 3);
  });

  test('a new local step clears the redo stack', () {
    local(d, [shape('a')]);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 1}),
    ]);
    h.undo();
    expect(h.canRedo, isTrue);
    local(d, [
      UpdateOp(const NodeId('a'), {K.y: 1}),
    ]);
    expect(h.canRedo, isFalse);
  });

  group('rollback', () {
    test('reverts the step, leaves nothing to redo, and closes it', () {
      var notified = 0;
      local(d, [shape('a')], label: 'add');
      h.changed.listen((_) => notified++);
      for (var i = 1; i <= 5; i++) {
        local(
          d,
          [
            UpdateOp(const NodeId('a'), {K.x: i}),
          ],
          mergeKey: 'drag',
          label: 'move',
        );
      }
      expect(h.rollback(), isTrue);
      expect(xOf(d, 'a'), 0);
      expect(h.canRedo, isFalse);
      expect(h.undoLabel, 'add');
      expect(notified, 6);
      local(
        d,
        [
          UpdateOp(const NodeId('a'), {K.x: 9}),
        ],
        mergeKey: 'drag',
        label: 'move',
      );
      h.undo();
      expect(xOf(d, 'a'), 0);
      expect(d.contains(const NodeId('a')), isTrue);
    });

    test('brings back the redo steps the step had cleared', () {
      local(d, [shape('a')], label: 'add');
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 1}),
      ], label: 'one');
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 2}),
      ], label: 'two');
      h.undo();
      h.undo();
      expect(xOf(d, 'a'), 0);
      local(
        d,
        [
          UpdateOp(const NodeId('a'), {K.y: 7}),
        ],
        mergeKey: 'drag',
        label: 'move',
      );
      expect(h.canRedo, isFalse);
      expect(h.rollback(), isTrue);
      expect(h.undoLabel, 'add');
      expect(h.redoLabel, 'one');
      expect(h.redo(), isTrue);
      expect(h.redo(), isTrue);
      expect(xOf(d, 'a'), 2);
      expect(d.nodeAs<ShapeNode>(const NodeId('a'))!.y, 0);
      expect(h.canRedo, isFalse);
    });

    test('does not resurrect redo steps once the stacks moved', () {
      local(d, [shape('a')], label: 'add');
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 1}),
      ], label: 'one');
      h.undo();
      local(d, [
        UpdateOp(const NodeId('a'), {K.y: 7}),
      ], label: 'other');
      h.undo();
      h.redo();
      expect(h.rollback(), isTrue);
      expect(d.nodeAs<ShapeNode>(const NodeId('a'))!.y, 0);
      expect(h.canRedo, isFalse);
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 3}),
      ]);
      expect(h.rollback(), isTrue);
      expect(h.canRedo, isFalse);
      expect(xOf(d, 'a'), 0);
    });

    test('a rolled-back group restores what it cleared', () {
      local(d, [shape('a')], label: 'add');
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 1}),
      ], label: 'one');
      h.undo();
      h.group('arrange', () {
        local(d, [shape('b', order: 'W')]);
        local(d, [
          UpdateOp(const NodeId('b'), {K.x: 4}),
        ]);
      });
      expect(h.rollback(), isTrue);
      expect(d.contains(const NodeId('b')), isFalse);
      expect(h.redoLabel, 'one');
    });

    test('with nothing to roll back returns false; refused inside a group', () {
      expect(h.rollback(), isFalse);
      local(d, [shape('a')]);
      h.group('g', () {
        expect(h.rollback, throwsStateError);
      });
      expect(d.contains(const NodeId('a')), isTrue);
      expect(h.canUndo, isTrue);
    });

    test('reports what it could not revert', () {
      final drops = <HistoryDrop>[];
      h.dropped.listen(drops.add);
      local(d, [shape('a'), shape('b', order: 'W')], label: 'add');
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 5}),
        UpdateOp(const NodeId('b'), {K.x: 5}),
      ], label: 'move');
      remote(d, [const DeleteOp(NodeId('a'))]);
      expect(h.rollback(), isTrue);
      expect(xOf(d, 'b'), 0);
      expect(drops.single.label, 'move');
      expect(drops.single.isUndo, isTrue);
      expect(h.canRedo, isFalse);
    });
  });

  test('group: nested transactions become one step', () {
    local(d, [shape('a')]);
    final before = snapshot(d);
    h.group('arrange', () {
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 1}),
      ], mergeKey: 'm');
      h.group('inner', () {
        local(d, [shape('b', order: 'W')]);
        local(d, [
          UpdateOp(const NodeId('a'), {K.x: 2}),
        ], mergeKey: 'm');
      });
      local(d, [create('g', NodeKind.group, parent: layer1, order: 'X')]);
      expect(() => h.undo(), throwsStateError);
    });
    expect(h.undoLabel, 'arrange');
    final after = snapshot(d);
    h.undo();
    expectNodes(d, before);
    h.redo();
    expectNodes(d, after);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 3}),
    ], mergeKey: 'm');
    h.undo();
    expectNodes(d, after);
    h.group('nothing', () {});
    expect(h.undoLabel, 'arrange');
  });

  test('limit drops the oldest steps', () {
    h.dispose();
    h = History(d, limit: 3);
    local(d, [shape('a')]);
    for (var i = 1; i <= 5; i++) {
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: i}),
      ]);
    }
    var undone = 0;
    while (h.undo()) {
      undone++;
    }
    expect(undone, 3);
    expect(xOf(d, 'a'), 2);
  });

  test('remote, load and history transactions are not recorded', () {
    remote(d, [
      shape('a', extra: {K.x: 5}),
    ]);
    d.apply(Transaction([shape('b', order: 'W')], origin: TxOrigin.load));
    d.apply(Transaction([shape('c', order: 'X')], origin: TxOrigin.history));
    expect(h.canUndo, isFalse);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 5.0}),
    ]);
    expect(h.canUndo, isFalse);
  });

  test('undo skips parts deleted remotely and never throws', () {
    local(d, [shape('a'), shape('b', order: 'W')]);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 10}),
      UpdateOp(const NodeId('b'), {K.x: 20}),
    ]);
    remote(d, [const DeleteOp(NodeId('a'))]);
    expect(h.undo(), isTrue);
    expect(d.contains(const NodeId('a')), isFalse);
    expect(xOf(d, 'b'), 0);
    expect(h.undo(), isTrue);
    expect(d.contains(const NodeId('b')), isFalse);
    expect(h.redo(), isTrue);
    expect(d.contains(const NodeId('b')), isTrue);
  });

  test('undo of a step whose every op was invalidated consumes the step', () {
    local(d, [shape('a')]);
    local(d, [
      UpdateOp(const NodeId('a'), {K.x: 10}),
    ]);
    remote(d, [const DeleteOp(NodeId('a'))]);
    expect(h.undo(), isTrue);
    expect(h.canRedo, isFalse);
    expect(h.undoLabel, '');
  });

  test('clear forgets everything', () {
    local(d, [shape('a')]);
    h.undo();
    h.clear();
    expect(h.canUndo || h.canRedo, isFalse);
  });

  test('a disposed history stops recording', () {
    h.dispose();
    local(d, [shape('a')]);
    expect(h.canUndo, isFalse);
    h = History(d);
  });

  group('dropped', () {
    test('ops that cannot be re-applied are reported, not silently lost', () {
      final drops = <HistoryDrop>[];
      h.dropped.listen(drops.add);
      local(d, [shape('a'), shape('b', order: 'W')], label: 'add');
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 10}),
        UpdateOp(const NodeId('b'), {K.x: 20}),
      ], label: 'move');
      remote(d, [const DeleteOp(NodeId('a'))]);
      h.undo();
      expect(drops, hasLength(1));
      expect(drops.single.isUndo, isTrue);
      expect(drops.single.label, 'move');
      expect(drops.single.ops.single.id, const NodeId('a'));
      expect(drops.single.reasons, hasLength(1));
      expect(() => drops.single.ops.clear(), throwsUnsupportedError);
      expect(xOf(d, 'b'), 0);
    });

    test('undo keeps a created node that now holds content of others', () {
      final drops = <HistoryDrop>[];
      h.dropped.listen(drops.add);
      local(d, [
        create('g', NodeKind.group, parent: layer1),
        shape('mine', parent: const NodeId('g')),
        shape('solo', order: 'X'),
      ], label: 'make');
      remote(d, [shape('theirs', parent: const NodeId('g'), order: 'W')]);
      expect(h.undo(), isTrue);
      expect(d.contains(const NodeId('solo')), isFalse);
      expect(d.contains(const NodeId('g')), isTrue);
      expect(d.contains(const NodeId('mine')), isTrue);
      expect(d.contains(const NodeId('theirs')), isTrue);
      expect(drops.single.ops, [const DeleteOp(NodeId('g'))]);
      expectIndexesConsistent(d);
    });

    test('undo deletes a created node whose foreign child the step moves '
        'back out', () {
      local(d, [shape('s')]);
      local(d, [
        create('g', NodeKind.group, parent: layer1, order: 'W'),
        UpdateOp(const NodeId('s'), {K.parent: 'g'}),
      ]);
      h.undo();
      expect(d.contains(const NodeId('g')), isFalse);
      expect(d.node(const NodeId('s'))!.parent, layer1);
    });

    test('redo of a delete keeps a node that now holds content of others', () {
      final drops = <HistoryDrop>[];
      h.dropped.listen(drops.add);
      local(d, [create('g', NodeKind.group, parent: layer1)]);
      local(d, [const DeleteOp(NodeId('g'))], label: 'delete');
      h.undo();
      remote(d, [shape('theirs', parent: const NodeId('g'))]);
      expect(h.redo(), isTrue);
      expect(d.contains(const NodeId('theirs')), isTrue);
      expect(drops.single.isUndo, isFalse);
      expect(drops.single.label, 'delete');
    });
  });

  group('robustness', () {
    test('undo with nothing to undo also closes the open step', () {
      local(d, [shape('a')]);
      h.undo();
      h.redo();
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 1}),
      ], mergeKey: 'k');
      h.clear();
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 2}),
      ], mergeKey: 'k');
      expect(h.undo(), isTrue);
      expect(h.undo(), isFalse);
      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 3}),
      ], mergeKey: 'k');
      h.undo();
      expect(xOf(d, 'a'), 1);
    });

    test('a re-entrant undo throws before changing anything', () {
      local(d, [shape('a')]);
      Object? error;
      final stop = d.changes.listen((c) {
        if (c.transaction.origin != TxOrigin.remote) return;
        expect(d.isApplying, isTrue);
        try {
          h.undo();
        } on StateError catch (e) {
          error = e;
        }
      });
      remote(d, [shape('b', order: 'W')]);
      stop();
      expect(error, isA<StateError>());
      expect(d.isApplying, isFalse);
      expect(h.undo(), isTrue);
      expect(d.contains(const NodeId('a')), isFalse);
    });

    test('a merged gesture that starts with a create stays one create', () {
      local(d, [shape('s')], mergeKey: 'draw');
      for (var i = 1; i <= 50; i++) {
        local(d, [
          UpdateOp(const NodeId('s'), {K.w: i}),
        ], mergeKey: 'draw');
      }
      List<Op>? undoOps;
      d.changes.listen((c) => undoOps = c.transaction.ops);
      h.undo();
      expect(undoOps, [const DeleteOp(NodeId('s'))]);
      h.redo();
      expect(d.nodeAs<ShapeNode>(const NodeId('s'))!.w, 50);
    });
  });
}
