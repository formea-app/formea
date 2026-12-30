library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

enum PdfProblem { password, broken, tooLarge }

final class PdfOpenException implements Exception {
  const PdfOpenException(this.problem, [this.detail = '']);

  final PdfProblem problem;

  final String detail;

  @override
  String toString() => 'PdfOpenException(${problem.name}) $detail';
}

typedef PdfPageSize = ({double width, double height});

final class PdfPageText {
  const PdfPageText(this.text, [this.boxes = const []]);

  static const PdfPageText none = PdfPageText('');

  final String text;

  final List<ui.Rect> boxes;

  List<ui.Rect> linesOf(int start, int end) {
    final out = <ui.Rect>[];
    for (var i = start; i < end && i < boxes.length; i++) {
      final b = boxes[i];
      if (b.width <= 0 || b.height <= 0) continue;
      final last = out.isEmpty ? null : out.last;
      if (last != null && sameLine(last, b)) {
        out.last = last.expandToInclude(b);
      } else {
        out.add(b);
      }
    }
    return out;
  }

  static bool sameLine(ui.Rect a, ui.Rect b) {
    final shared = math.min(a.bottom, b.bottom) - math.max(a.top, b.top);
    return shared > math.min(a.height, b.height) / 2;
  }
}

typedef PdfOutlineEntry = ({String title, int depth, int page});

abstract interface class PdfFile {
  int get pageCount;

  PdfPageSize pageSize(int index);

  Future<ui.Image> render(int index, int widthPx);

  Future<PdfPageText> text(int index);

  Future<List<PdfOutlineEntry>> outline();

  Future<void> close();
}

abstract interface class PdfEngine {
  Future<PdfFile> open(Uint8List bytes);
}

bool looksLikePdf(Uint8List bytes) {
  final end = bytes.length < 1024 ? bytes.length : 1024;
  for (var i = 0; i + 5 <= end; i++) {
    if (bytes[i] == 0x25 &&
        bytes[i + 1] == 0x50 &&
        bytes[i + 2] == 0x44 &&
        bytes[i + 3] == 0x46 &&
        bytes[i + 4] == 0x2D) {
      return true;
    }
  }
  return false;
}
