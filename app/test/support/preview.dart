import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final String? previewDir = Platform.environment['BOARD_PREVIEW_DIR'];

const double contactSheetMaxWidth = 1800;

void setPreviewWindow(WidgetTester tester, Size size, {bool phone = true}) {
  final (top, bottom) = !phone
      ? (0.0, 0.0)
      : size.height < 700
      ? (20.0, 0.0)
      : (47.0, 34.0);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: top, bottom: bottom)
    ..viewPadding = FakeViewPadding(top: top, bottom: bottom);
  addTearDown(tester.view.reset);
}

Future<void> _repaint(WidgetTester tester, RenderObject root) async {
  void mark(RenderObject r) {
    r.markNeedsPaint();
    r.visitChildren(mark);
  }

  mark(root);
  await tester.pump();
}

Future<void> writeShot(
  WidgetTester tester,
  GlobalKey boundary,
  String name, {
  double pixelRatio = 2,
}) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  debugDisableShadows = false;
  try {
    await _repaint(tester, render);
    await tester.runAsync(() async {
      final image = await render.toImage(pixelRatio: pixelRatio);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$previewDir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  } finally {
    debugDisableShadows = true;
    await _repaint(tester, render);
  }
}

Future<void> writeContactSheet(
  WidgetTester tester,
  String name,
  List<String> names, {
  int columns = 4,
  Color background = const Color(0xFF8E8E93),
}) => tester.runAsync(() async {
  const gap = 12.0;
  final tileWidth = ((contactSheetMaxWidth - (columns + 1) * gap) / columns)
      .floorToDouble();
  final images = <ui.Image>[];
  for (final n in names) {
    final bytes = File('$previewDir/$n.png').readAsBytesSync();
    final codec = await ui.instantiateImageCodec(bytes);
    images.add((await codec.getNextFrame()).image);
    codec.dispose();
  }
  double heightOf(ui.Image i) => tileWidth * i.height / i.width;
  final rows = (images.length / columns).ceil();
  final rowHeights = [
    for (var r = 0; r < rows; r++)
      images
          .skip(r * columns)
          .take(columns)
          .map(heightOf)
          .fold<double>(0, math.max),
  ];
  final width = columns * tileWidth + (columns + 1) * gap;
  final height = rowHeights.fold<double>(gap, (h, r) => h + r + gap);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Rect.fromLTWH(0, 0, width, height), Paint()..color = background);
  var top = gap;
  for (var r = 0; r < rows; r++) {
    for (var c = 0; c < columns; c++) {
      final i = r * columns + c;
      if (i >= images.length) break;
      final image = images[i];
      final src = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );
      final dst = Rect.fromLTWH(
        gap + c * (tileWidth + gap),
        top,
        tileWidth,
        heightOf(image),
      );
      canvas.drawImageRect(
        image,
        src,
        dst,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    top += rowHeights[r] + gap;
  }
  final picture = recorder.endRecording();
  final sheet = await picture.toImage(width.round(), height.round());
  final png = await sheet.toByteData(format: ui.ImageByteFormat.png);
  File('$previewDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  sheet.dispose();
  picture.dispose();
  for (final i in images) {
    i.dispose();
  }
});
