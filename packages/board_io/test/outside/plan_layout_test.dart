import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/plan_layout.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  group('layoutBlocks', () {
    test('single pieces stack top to bottom with the gap', () {
      final offsets = layoutBlocks(
        [
          PlanBlock.single(const PieceSize(100, 50)),
          PlanBlock.single(const PieceSize(10, 10)),
          PlanBlock.single(const PieceSize(300, 0)),
          PlanBlock.single(const PieceSize(20, 20)),
        ],
        rowWidth: 840,
        gap: 24,
      );
      expect(offsets, const [
        Vec2(0, 0),
        Vec2(0, 74),
        Vec2(0, 108),
        Vec2(0, 132),
      ]);
    });

    test(
      'a row wraps at the row width; a too-wide piece gets its own line',
      () {
        final offsets = layoutBlocks(
          [
            PlanBlock.single(const PieceSize(200, 40)),
            PlanBlock.row(const [
              PieceSize(300, 100),
              PieceSize(300, 150),
              PieceSize(300, 80),
              PieceSize(1000, 10),
              PieceSize(10, 10),
            ]),
            PlanBlock.single(const PieceSize(5, 5)),
          ],
          rowWidth: 840,
          gap: 24,
        );
        expect(offsets, const [
          Vec2(0, 0),
          Vec2(0, 64),
          Vec2(324, 64),
          Vec2(0, 238),
          Vec2(0, 342),
          Vec2(0, 376),
          Vec2(0, 410),
        ]);
      },
    );

    test('non-finite or negative sizes count as zero', () {
      final offsets = layoutBlocks(
        [
          PlanBlock.single(const PieceSize(double.nan, double.infinity)),
          PlanBlock.single(const PieceSize(-5, -5)),
          PlanBlock.single(const PieceSize(1, 1)),
        ],
        rowWidth: 840,
        gap: 24,
      );
      expect(offsets, const [Vec2(0, 0), Vec2(0, 24), Vec2(0, 48)]);
    });
  });

  test('a multi-piece plan starts at the origin and keeps reading order', () {
    final plan = interpret(
      OutsideContent(
        items: [
          OutsideItem(forms: {'image/png': png(120, 80)}),
          OutsideItem.text('caption'),
          OutsideItem(forms: {'image/gif': gif(30, 30)}),
        ],
        origin: OutsideOrigin.drop,
      ),
    );
    final nodes = nodesOf(plan).cast<BoxedNode>();
    expect(
      [for (final n in nodes) (n.x, n.y)],
      [(0.0, 0.0), (0.0, 104.0), (0.0, 104.0 + 40.0 + 24.0)],
    );
  });
}
