@Tags(['perf'])
library;

import 'package:test/test.dart';

import 'support.dart';

List<Node> _flatFile(int n, {required bool withOrders}) {
  final keys = withOrders ? FractionalIndex.nBetween(null, null, n) : null;
  return [
    DocNode(NodeId.root, Props.empty),
    PageNode(const NodeId('p'), Props({K.parent: 'root', K.order: 'V'})),
    LayerNode(const NodeId('l'), Props({K.parent: 'p', K.order: 'V'})),
    for (var i = 0; i < n; i++)
      ShapeNode(
        NodeId('s$i'),
        Props({K.parent: 'l', if (keys != null) K.order: keys[i], K.x: i}),
      ),
  ];
}

void main() {
  test('opening a 10 000-node file whose nodes carry no order is not '
      'quadratic', () {
    final valid = _flatFile(10000, withOrders: true);
    final noOrder = _flatFile(10000, withOrders: false);
    final sw = Stopwatch()..start();
    Document.fromNodes(valid);
    final tValid = sw.elapsedMilliseconds;
    sw.reset();
    final d = Document.fromNodes(noOrder);
    final tNoOrder = sw.elapsedMilliseconds;
    // ignore: avoid_print
    print(
      'fromNodes 10k: valid orders ${tValid}ms, missing orders '
      '${tNoOrder}ms',
    );
    expect(d.childrenOf(const NodeId('l')).length, 10000);
    expect(tNoOrder, lessThan(7500));
  });

  test('a remote transaction creating 3 000 nodes without order is not '
      'quadratic', () {
    final d = Document.blank(ids: SequentialIdGenerator());
    final ops = [
      for (var i = 0; i < 3000; i++)
        CreateOp(
          NodeId('r$i'),
          NodeKind.shape,
          Props({K.parent: 'n2', K.x: i}),
        ),
    ];
    final sw = Stopwatch()..start();
    applyRemote(d, ops);
    // ignore: avoid_print
    print('remote 3k creates without order: ${sw.elapsedMilliseconds}ms');
    expect(sw.elapsedMilliseconds, lessThan(1000));
  });

  test('with a reader between frames, a sibling list is copied at most '
      'once per parent per transaction', () {
    final d = Document.blank(ids: SequentialIdGenerator());
    final keys = FractionalIndex.nBetween(null, null, 50000);
    d.apply(
      Transaction([
        for (var i = 0; i < 50000; i++)
          CreateOp(
            NodeId('s$i'),
            NodeKind.shape,
            Props({K.parent: 'n2', K.order: keys[i]}),
          ),
      ]),
    );
    const layer = NodeId('n2');
    d.childrenOf(layer);
    int perFrame(int nodes, {required bool readEachFrame}) {
      final sw = Stopwatch()..start();
      for (var f = 0; f < 100; f++) {
        d.apply(
          Transaction(
            [
              for (var i = 0; i < nodes; i++)
                UpdateOp(NodeId('s${i * 97}'), {K.x: f}),
            ],
            mergeKey: 'drag',
            interim: true,
          ),
        );
        if (readEachFrame) d.childrenOf(layer);
      }
      return sw.elapsedMicroseconds ~/ 100;
    }

    perFrame(1, readEachFrame: true);
    final one = perFrame(1, readEachFrame: false);
    final oneRead = perFrame(1, readEachFrame: true);
    final many = perFrame(500, readEachFrame: false);
    final manyRead = perFrame(500, readEachFrame: true);
    // ignore: avoid_print
    print(
      'per frame: 1 update ${one}us, with reads ${oneRead}us; '
      '500 updates ${many}us, with reads ${manyRead}us',
    );
    const oneCopyBudgetUs = 5000;
    expect(oneRead, lessThan(one + oneCopyBudgetUs));
    expect(manyRead, lessThan(many + oneCopyBudgetUs));
    expect(one, lessThan(1000));
  });
}
