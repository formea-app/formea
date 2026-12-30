library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import '../render/convert.dart';
import '../render/fonts.dart';

void paintVideoWatermark(
  ui.Canvas canvas,
  String? mark, {
  required int width,
  required int height,
}) {
  if (mark == null || mark.isEmpty) return;
  final side = math.min(width, height).toDouble();
  final fontSize = side * 0.026;
  final builder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            fontFamily: BoardFonts.engineFamily(BoardFonts.inter),
            fontSize: fontSize,
            fontWeight: ui.FontWeight.w600,
            maxLines: 1,
          ),
        )
        ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF3A3A3A)))
        ..addText(mark);
  final paragraph = builder.build()
    ..layout(const ui.ParagraphConstraints(width: double.infinity));
  final padX = fontSize * 0.8, padY = fontSize * 0.45;
  final margin = side * 0.035;
  final w = paragraph.maxIntrinsicWidth + 2 * padX;
  final h = paragraph.height + 2 * padY;
  final plate = ui.Rect.fromLTWH(width - margin - w, height - margin - h, w, h);
  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(plate, ui.Radius.circular(h / 2)),
    ui.Paint()..color = const ui.Color(0xD9FFFFFF),
  );
  canvas.drawParagraph(paragraph, plate.topLeft + ui.Offset(padX, padY));
  paragraph.dispose();
}

void paintVideoEndCard(
  ui.Canvas canvas,
  String words, {
  required int width,
  required int height,
  required VideoBoard board,
  double opacity = 1,
}) {
  if (opacity <= 0 || words.isEmpty) return;
  final frame = ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  final layered = opacity < 1;
  if (layered) {
    canvas.saveLayer(
      frame,
      ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, opacity),
    );
  }
  canvas.drawRect(
    frame,
    ui.Paint()..color = toUiColor(board.background ?? ColorValue.white),
  );
  final side = math.min(width, height).toDouble();
  final builder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            fontFamily: BoardFonts.engineFamily(BoardFonts.inter),
            fontSize: side * 0.06,
            fontWeight: ui.FontWeight.w600,
            textAlign: ui.TextAlign.center,
            maxLines: 3,
          ),
        )
        ..pushStyle(
          ui.TextStyle(
            color: board.isDark
                ? const ui.Color(0xFFF3F1EA)
                : const ui.Color(0xFF26282B),
          ),
        )
        ..addText(words);
  final paragraph = builder.build()
    ..layout(ui.ParagraphConstraints(width: width - 2 * side * 0.08));
  canvas.drawParagraph(
    paragraph,
    ui.Offset(side * 0.08, (height - paragraph.height) / 2),
  );
  paragraph.dispose();
  if (layered) canvas.restore();
}
