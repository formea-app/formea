@Tags(['perf'])
library;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

void main() {
  test('50 000 nodes: lookups, childrenOf, moving 1 000 nodes', () {
    final report = StringBuffer();
    void log(String s) => report.writeln(s);
    double ms(Stopwatch s) => s.elapsedMicroseconds / 1000;

    final d = Document.blank(ids: SequentialIdGenerator(prefix: 'p'));
    final page = d.pages.single.id;
    final build = Stopwatch()..start();
    final ops = <Op>[];
    final layerOrders = FractionalIndex.nBetween(null, null, 10);
    for (var l = 0; l < 10; l++) {
      ops.add(
        CreateOp(
          NodeId('L$l'),
          NodeKind.layer,
          Props(LayerNode.createProps(parent: page, order: layerOrders[l])),
        ),
      );
    }
    final orders = FractionalIndex.nBetween(null, null, 5000);
    for (var l = 0; l < 10; l++) {
      for (var i = 0; i < 4999; i++) {
        ops.add(
          CreateOp(
            NodeId('s${l}_$i'),
            NodeKind.shape,
            Props(
              ShapeNode.createProps(
                parent: NodeId('L$l'),
                order: orders[i],
                x: i * 2.0,
                y: l * 10.0,
                text: RichText.plain('Shape $i'),
              ),
            ),
          ),
        );
      }
    }
    d.apply(Transaction(ops, origin: TxOrigin.load));
    build.stop();
    expect(d.nodeCount, greaterThanOrEqualTo(50000));
    log('nodes: ${d.nodeCount}');
    log('build (one load transaction): ${ms(build).toStringAsFixed(1)} ms');

    final lookups = Stopwatch()..start();
    var found = 0;
    for (var r = 0; r < 20; r++) {
      for (var i = 0; i < 4999; i++) {
        if (d.node(NodeId('s3_$i')) != null) found++;
      }
    }
    lookups.stop();
    expect(found, 20 * 4999);
    final perLookupUs = lookups.elapsedMicroseconds / found;
    log('node(id): ${perLookupUs.toStringAsFixed(3)} µs/lookup');
    expect(perLookupUs, lessThan(10));

    final first = Stopwatch()..start();
    d.childrenOf(const NodeId('L0'));
    first.stop();
    final again = Stopwatch()..start();
    for (var i = 0; i < 1000; i++) {
      d.childrenOf(const NodeId('L0'));
    }
    again.stop();
    final perCallUs = again.elapsedMicroseconds / 1000;
    log(
      'childrenOf first call (5 000 children): ${ms(first).toStringAsFixed(2)} ms',
    );
    log('childrenOf cached: ${perCallUs.toStringAsFixed(3)} µs/call');
    expect(perCallUs, lessThan(50));

    final history = History(d);
    final times = <double>[];
    for (var frame = 0; frame < 30; frame++) {
      final move = [
        for (var i = 0; i < 500; i++) ...[
          UpdateOp(NodeId('s0_$i'), {K.x: i * 2.0 + frame, K.y: frame * 1.0}),
          UpdateOp(NodeId('s1_$i'), {K.x: i * 2.0 + frame, K.y: frame * 1.0}),
        ],
      ];
      d.childrenOf(const NodeId('L0'));
      final sw = Stopwatch()..start();
      d.apply(Transaction(move, mergeKey: 'drag', interim: frame < 29));
      sw.stop();
      times.add(ms(sw));
    }
    times.sort();
    final median = times[times.length ~/ 2];
    log(
      'move 1 000 nodes: median ${median.toStringAsFixed(2)} ms, '
      'best ${times.first.toStringAsFixed(2)} ms, '
      'worst ${times.last.toStringAsFixed(2)} ms (30 frames)',
    );
    expect(median, lessThan(50));

    final afterMove = Stopwatch()..start();
    d.childrenOf(const NodeId('L0'));
    afterMove.stop();
    log('childrenOf after the move: ${ms(afterMove).toStringAsFixed(3)} ms');
    expect(ms(afterMove), lessThan(5));

    final undo = Stopwatch()..start();
    history.undo();
    undo.stop();
    log('undo of the merged drag: ${ms(undo).toStringAsFixed(2)} ms');
    expect(d.nodeAs<ShapeNode>(const NodeId('s0_10'))!.x, 20);
    expect(ms(undo), lessThan(100));

    final top = d.orderAtEnd(const NodeId('L2'));
    final reorder = [
      for (var i = 0; i < 1000; i++)
        UpdateOp(NodeId('s2_$i'), {
          K.order: '$top${FractionalIndex.digits[1 + i % 61]}',
        }),
    ];
    final ro = Stopwatch()..start();
    d.apply(Transaction(reorder));
    ro.stop();
    final resort = Stopwatch()..start();
    d.childrenOf(const NodeId('L2'));
    resort.stop();
    log(
      're-order 1 000 nodes: ${ms(ro).toStringAsFixed(2)} ms; '
      're-sort 5 000 children: ${ms(resort).toStringAsFixed(2)} ms',
    );
    expect(ms(ro), lessThan(50));
    history.dispose();

    // ignore: avoid_print
    print(report);
  });
}
