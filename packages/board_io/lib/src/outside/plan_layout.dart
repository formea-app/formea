library;

import 'package:board_core/board_core.dart';

final class PieceSize {
  const PieceSize(this.width, this.height);

  final double width;

  final double height;

  double get w => width.isFinite && width > 0 ? width : 0;

  double get h => height.isFinite && height > 0 ? height : 0;
}

final class PlanBlock {
  PlanBlock.single(PieceSize piece) : pieces = [piece], isRow = false;

  PlanBlock.row(List<PieceSize> pieces)
    : pieces = List.unmodifiable(pieces),
      isRow = true;

  final List<PieceSize> pieces;

  final bool isRow;
}

List<Vec2> layoutBlocks(
  List<PlanBlock> blocks, {
  required double rowWidth,
  required double gap,
}) {
  final out = <Vec2>[];
  var y = 0.0;
  var first = true;
  for (final block in blocks) {
    if (!first) y += gap;
    first = false;
    if (!block.isRow) {
      out.add(Vec2(0, y));
      y += block.pieces.single.h;
      continue;
    }
    var x = 0.0, lineHeight = 0.0;
    for (final piece in block.pieces) {
      if (x > 0 && x + piece.w > rowWidth) {
        y += lineHeight + gap;
        x = 0;
        lineHeight = 0;
      }
      out.add(Vec2(x, y));
      x += piece.w + gap;
      if (piece.h > lineHeight) lineHeight = piece.h;
    }
    y += lineHeight;
  }
  return out;
}
