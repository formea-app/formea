import 'package:board_app/sync/board_ops.dart';
import 'package:board_core/board_core.dart';
import 'package:board_sync/board_sync.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> dump(Document doc) {
  final ids = [for (final n in doc.allNodes) n.id.value]..sort();
  return {for (final id in ids) id: doc.node(NodeId(id))!.toJson()};
}

Document sample({int shapes = 3, String title = 'Plan'}) {
  final doc = Document.blank(profile: BoardProfile.diagram);
  final layer = doc.childrenOf(doc.pages.first.id).first.id;
  final orders = FractionalIndex.nBetween(null, null, shapes);
  doc.apply(
    Transaction([
      UpdateOp(NodeId.root, {K.title: title}),
      for (var i = 0; i < shapes; i++)
        CreateOp(
          NodeId('s$i'),
          NodeKind.shape,
          Props({
            ...ShapeNode.createProps(parent: layer, order: orders[i]),
            'x': i * 10,
            'text': 'shape number $i with some words',
          }),
        ),
    ]),
  );
  return doc;
}

List<RemoteBatch> asLog(List<List<Op>> batches) => [
  for (var i = 0; i < batches.length; i++)
    RemoteBatch.fromJson(
      RemoteBatch(
        seq: i + 1,
        clientId: 'a',
        txId: 't$i',
        ops: batches[i],
      ).toJson(),
    ),
];

void main() {
  test('jsonb size counts the spaces Postgres prints', () {
    expect(
      jsonbBytes({
        'a': 1,
        'b': [1, 2],
      }),
      21,
    );
    expect(jsonbBytes(<Object?>[]), 2);
    expect(jsonbBytes('é'), 4);
  });

  test('a document uploads and replays into the same document', () {
    final doc = sample();
    final batches = uploadBatches(doc);
    expect(batches, hasLength(1));
    final copy = replayBoard(asLog(batches));
    expect(dump(copy), dump(doc));
    expect(copy.root.title, 'Plan');
  });

  test('a large document is cut into batches under the limit', () {
    final doc = sample(shapes: 400);
    final batches = uploadBatches(doc, limit: 8000);
    expect(batches.length, greaterThan(5));
    for (final b in batches) {
      expect(jsonbBytes([for (final op in b) op.toJson()]), lessThan(8000));
    }
    expect(dump(replayBoard(asLog(batches))), dump(doc));
  });

  test('a replay keeps no placeholder page once the log has its own', () {
    final copy = replayBoard(asLog(uploadBatches(sample())));
    expect(copy.node(placeholderPage), isNull);
    expect(copy.node(placeholderLayer), isNull);
    expect(copy.pages, hasLength(1));
  });

  test('the files named in a batch are found wherever they are', () {
    final id = 'ab' * 32;
    final other = 'cd' * 32;
    final ops = [
      CreateOp(
        const NodeId('i1'),
        NodeKind.image,
        Props({'asset': id, 'parent': 'x', 'order': 'V'}),
      ),
      UpdateOp(const NodeId('p1'), {
        'recordings': [
          {'asset': other},
        ],
        'name': 'not a file',
      }),
    ];
    expect(assetIdsIn(ops), {id, other});
  });
}
