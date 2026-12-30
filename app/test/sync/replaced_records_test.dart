import 'dart:convert';

import 'package:board_app/sync/board_ops.dart';
import 'package:board_app/sync/replaced_records.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_sync/board_sync.dart';
import 'package:flutter_test/flutter_test.dart';

const String _word = 'hunter2';

String _file(String cells) =>
    '<mxfile><diagram id="p" name="One"><mxGraphModel><root>'
    '<mxCell id="0"/><mxCell id="1" parent="0"/>$cells'
    '</root></mxGraphModel></diagram></mxfile>';

String _box(String id, String label, {String more = '', String style = ''}) =>
    '<mxCell id="$id" value="$label" style="rounded=1;$style" vertex="1" '
    'parent="1" $more><mxGeometry x="10" y="10" width="120" height="60" '
    'as="geometry"/></mxCell>';

bool _holds(Document document, [String word = _word]) =>
    jsonEncode([for (final n in document.allNodes) n.toJson()]).contains(word);

final class _Person {
  _Person(this.hub, this.name, List<Node> nodes, {SyncQueueState? resume})
    : document = Document.fromNodes(nodes),
      link = hub.connect(name) {
    history = History(document);
    engine = SyncEngine(
      document: document,
      transport: link,
      clientId: name,
      lastSeq: hub.seq,
      resume: resume,
      filter: ReplacedRecords(document),
    )..start();
  }

  final MemorySyncHub hub;
  final String name;
  final Document document;
  final MemorySyncTransport link;
  late final History history;
  late final SyncEngine engine;

  Node called(String text) =>
      document.allNodes.firstWhere((n) => '${n.props[K.text]}'.contains(text));

  void edit(List<Op> ops) => document.apply(Transaction(ops, label: 'edit'));

  void type(Node n, String text) => edit([
    UpdateOp(n.id, {K.text: RichText.plain(text).toJson()}),
  ]);
}

Future<void> _settle() async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  (MemorySyncHub, List<Node>) shared(String cells) {
    final mine = DrawioImporter.import(
      _file(cells),
      shapes: StandardShapes.registry(),
    ).document;
    final hub = MemorySyncHub(
      nodes: replayBoard([
        for (final (i, ops) in uploadBatches(mine).indexed)
          RemoteBatch(seq: i + 1, clientId: 'a', txId: 'u$i', ops: ops),
      ]).allNodes,
    );
    return (hub, mine.toNodeList());
  }

  Future<List<bool>> held(MemorySyncHub hub, [String word = _word]) async {
    final snapshot = await hub.connect('new').snapshot();
    final joined = Document.fromNodes(snapshot.nodes);
    return [_holds(hub.document, word), _holds(joined, word)];
  }

  test('a label typed over', () async {
    final (hub, nodes) = shared(_box('a', _word));
    final a = _Person(hub, 'a', nodes);
    expect(await held(hub), everyElement(isTrue));
    a.type(a.called(_word), 'changed');
    await _settle();
    expect(await held(hub), everyElement(isFalse));
    expect(hub.log, hasLength(1));
    expect(_holds(a.document), isTrue);
  });

  test('a replay of the log from its start ends without it', () async {
    final mine = DrawioImporter.import(
      _file(_box('a', _word)),
      shapes: StandardShapes.registry(),
    ).document;
    final hub = MemorySyncHub();
    final link = hub.connect('up');
    for (final (i, ops) in uploadBatches(mine).indexed) {
      await link.push('u$i', ops);
    }
    final a = _Person(hub, 'a', mine.toNodeList());
    expect(_holds(replayBoard(hub.log)), isTrue);
    a.type(a.called(_word), 'changed');
    await _settle();
    expect(_holds(replayBoard(hub.log)), isFalse);
  });

  test('a label that is a box of its own, deleted', () async {
    final (hub, nodes) = shared(
      '<object id="a" label="%code%" placeholders="1" code="$_word">'
      '<mxCell style="shape=cylinder3;verticalLabelPosition=bottom;'
      'verticalAlign=top;" vertex="1" parent="1"><mxGeometry x="10" y="10" '
      'width="60" height="60" as="geometry"/></mxCell></object>',
    );
    final a = _Person(hub, 'a', nodes);
    expect(await held(hub), everyElement(isTrue));
    final label = a.called(_word);
    label.props[K.shape] == 'basic.text'
        ? a.edit([DeleteOp(label.id)])
        : a.type(label, 'changed');
    await _settle();
    expect(await held(hub), everyElement(isFalse));
  });

  test('a shape deleted, and brought back', () async {
    final (hub, nodes) = shared(_box('a', _word) + _box('b', 'other'));
    final a = _Person(hub, 'a', nodes);
    a.type(a.called(_word), 'changed');
    final n = a.called('changed');
    a.edit([DeleteOp(n.id)]);
    await _settle();
    expect(await held(hub), everyElement(isFalse));
    a.history.undo();
    await _settle();
    expect(hub.document.node(n.id), isNotNull);
    expect(await held(hub), everyElement(isFalse));
  });

  test('edits made offline, one session and the next', () async {
    final (hub, nodes) = shared(_box('a', _word) + _box('b', 'secret two'));
    final a = _Person(hub, 'a', nodes);
    a.link.online = false;
    a.type(a.called(_word), 'changed');
    a.edit([DeleteOp(a.called('secret two').id)]);
    await _settle();
    expect(await held(hub), everyElement(isTrue));
    final queue = jsonDecode(jsonEncode(a.engine.queueState.toJson())) as Json;
    final saved = withoutReplaced(a.document.allNodes);
    await a.engine.dispose();

    final again = _Person(
      hub,
      'a',
      saved,
      resume: SyncQueueState.fromJson(queue),
    );
    await _settle();
    expect(again.engine.pending, isEmpty);
    expect(await held(hub), everyElement(isFalse));
    expect(await held(hub, 'secret two'), everyElement(isFalse));
  });

  test('edits made offline and sent in the same session', () async {
    final (hub, nodes) = shared(_box('a', _word));
    final a = _Person(hub, 'a', nodes);
    a.link.online = false;
    a.type(a.called(_word), 'one');
    a.type(a.called('one'), 'two');
    a.link.online = true;
    await _settle();
    expect(await held(hub), everyElement(isFalse));
    expect(a.engine.pending, isEmpty);
  });

  test('a second person types over it', () async {
    final (hub, nodes) = shared(_box('a', _word));
    final a = _Person(hub, 'a', nodes);
    final b = _Person(hub, 'b', hub.document.toNodeList());
    b.type(b.called(_word), 'changed');
    await _settle();
    expect(await held(hub), everyElement(isFalse));
    expect(_holds(a.document), isFalse);
    expect(_holds(b.document), isTrue);
  });

  test('two people at once: neither puts back what the other took out, '
      'and both properties stay', () async {
    final (hub, nodes) = shared(
      '<object id="a" label="$_word" owner="Ana">'
      '<mxCell style="rounded=1;" vertex="1" parent="1"><mxGeometry x="10" '
      'y="10" width="120" height="60" as="geometry"/></mxCell></object>',
    );
    final a = _Person(hub, 'a', nodes);
    final b = _Person(hub, 'b', hub.document.toNodeList());
    final id = a.called(_word).id;
    a.link.autoDeliver = false;
    b.type(b.called(_word), 'changed');
    b.edit([
      UpdateOp(id, {
        K.data: {...b.document.node(id)!.data, 'owner': 'Eva'},
      }),
    ]);
    await _settle();
    a.edit([
      UpdateOp(id, {K.link: 'https://example.com'}),
      UpdateOp(id, {
        K.data: {...a.document.node(id)!.data, 'note': 'A'},
      }),
    ]);
    await _settle();
    a.link
      ..autoDeliver = true
      ..deliver();
    await _settle();
    expect(await held(hub), everyElement(isFalse));
    expect(a.engine.pending, isEmpty);
    expect(b.engine.pending, isEmpty);
    final there = hub.document.node(id)!;
    expect(there.data['note'], 'A');
    expect(there.link, 'https://example.com');
    expect(RichText.fromJson(there.props[K.text]).plainText, 'changed');
  });

  test('undo after it went up brings back the text and the cell', () async {
    final (hub, nodes) = shared(_box('a', _word, style: 'glass=1;'));
    final a = _Person(hub, 'a', nodes);
    final before = jsonEncode(hub.document.node(a.called(_word).id)!.toJson());
    a.type(a.called(_word), 'changed');
    await _settle();
    expect(await held(hub), everyElement(isFalse));
    a.history.undo();
    await _settle();
    expect(jsonEncode(hub.document.node(a.called(_word).id)!.toJson()), before);
    a.history.redo();
    await _settle();
    expect(await held(hub), everyElement(isFalse));
  });

  test('replaced before it was shared: undo brings back the cell', () async {
    final mine = DrawioImporter.import(
      _file(_box('a', _word)),
      shapes: StandardShapes.registry(),
    ).document;
    final history = History(mine);
    final id = mine.allNodes.whereType<ShapeNode>().single.id;
    final before = jsonEncode(mine.node(id)!.toJson());
    mine.apply(
      Transaction([
        UpdateOp(id, {K.text: RichText.plain('changed').toJson()}),
      ], label: 'edit'),
    );
    final hub = MemorySyncHub(
      nodes: replayBoard([
        for (final (i, ops) in uploadBatches(mine).indexed)
          RemoteBatch(seq: i + 1, clientId: 'a', txId: 'u$i', ops: ops),
      ]).allNodes,
    );
    expect(_holds(hub.document), isFalse);
    final engine = SyncEngine(
      document: mine,
      transport: hub.connect('a'),
      clientId: 'a',
      filter: ReplacedRecords(mine),
    )..start();
    addTearDown(engine.dispose);
    history.undo();
    await _settle();
    expect(jsonEncode(hub.document.node(id)!.toJson()), before);
  });

  test('moving and colouring say nothing more than they did', () async {
    final (hub, nodes) = shared(_box('a', _word));
    final a = _Person(hub, 'a', nodes);
    a.edit([
      UpdateOp(a.called(_word).id, {K.x: 40, K.fill: '#ff0000'}),
    ]);
    await _settle();
    expect(hub.log.single.ops, hasLength(1));
  });

  test('records too large for one batch go in several, and the edit is not '
      'refused', () async {
    final long = 'lorem ipsum ' * 1500;
    final (hub, nodes) = shared(
      [
        for (var i = 0; i < 12; i++)
          '<object id="b$i" label="$_word $i" note="$long">'
              '<mxCell style="rounded=1;" vertex="1" parent="1"><mxGeometry '
              'width="120" height="60" as="geometry"/></mxCell></object>',
      ].join(),
    );
    hub.validate = (_, ops) =>
        jsonbBytes([for (final op in ops) op.toJson()]) > maxBatchBytes
        ? 'too_large'
        : null;
    final a = _Person(hub, 'a', nodes);
    final refused = <SyncRejection>[];
    a.engine.rejections.listen(refused.add);
    a.edit([
      for (final n in a.document.allNodes.whereType<ShapeNode>().toList())
        UpdateOp(n.id, {K.text: RichText.plain('short').toJson()}),
    ]);
    await _settle();
    expect(refused, isEmpty);
    expect(hub.log.length, greaterThan(3));
    expect(a.engine.pending, isEmpty);
    expect(await held(hub), everyElement(isFalse));
  });

  test('a large drawing: what it costs to type', () {
    final (_, nodes) = shared(
      [for (var i = 0; i < 1500; i++) _box('b$i', 'text $i')].join(),
    );
    final document = Document.fromNodes(nodes);
    final filter = ReplacedRecords(document);
    final n = document.allNodes.whereType<ShapeNode>().first;
    final ops = [
      UpdateOp(n.id, {K.text: RichText.plain('changed').toJson()}),
    ];
    document.apply(Transaction(ops));
    final watch = Stopwatch()..start();
    final also = filter.besides(document, ops);
    filter.outgoing(document, ops, also.first);
    // ignore: avoid_print
    print('1500 shapes: ${watch.elapsedMilliseconds} ms');
    expect(also.single, {n.id});
  });
}
