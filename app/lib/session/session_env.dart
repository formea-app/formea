library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';

import '../packs/my_shapes_store.dart';
import '../pdf/pdf_engine.dart';
import '../pdf/plugin_pdf_engine.dart';
import '../platform/image_normalizer.dart';
import '../platform/system_clipboard.dart';
import '../search/handwriting_reader.dart';
import 'clock.dart';
import 'renderer.dart';

final class SessionEnv {
  SessionEnv({
    required this.clock,
    required this.clipboard,
    required this.normalizer,
    required this.renderer,
    ShapeRegistry Function()? shapes,
    TextMeasurer Function()? measurer,
    this.shortcuts,
    this.autosaveDelay = const Duration(milliseconds: 1500),
    this.previewInterval = const Duration(seconds: 30),
    PdfEngine? pdfEngine,
    this.customShapes,
    this.handwriting,
  }) : shapes = shapes ?? StandardShapes.registry,
       measurer = measurer ?? FlutterTextMeasurer.new,
       pdfEngine = pdfEngine ?? PluginPdfEngine();

  final AppClock clock;

  final SystemClipboard clipboard;

  final ImageNormalizer normalizer;

  final DocumentRenderer renderer;

  final ShapeRegistry Function() shapes;

  final TextMeasurer Function() measurer;

  final ShortcutTable? shortcuts;

  final Duration autosaveDelay;

  final Duration previewInterval;

  final PdfEngine pdfEngine;

  final MyShapesStore? customShapes;

  final HandwritingReader? handwriting;
}
