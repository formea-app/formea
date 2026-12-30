library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:board_ui/src/theme/board_theme.dart';
import 'package:board_ui/src/theme/density.dart';
import 'package:board_ui/src/widgets/chrome_button.dart';
import 'package:board_ui/src/widgets/grouped_list.dart';
import 'package:board_ui/src/widgets/notice.dart';
import 'package:board_ui/src/widgets/screen_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../support/harness.dart' show host;
import 'catalog.dart';

final String? previewDir = Platform.environment['BOARD_PREVIEW_DIR'];

const Size phoneSize = Size(390, 844);

const Size mouseSize = Size(1280, 800);

const EdgeInsets phoneSafe = EdgeInsets.only(top: 47, bottom: 34);

const double _pixelRatio = 1.5;

Future<void> loadPreviewFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json'))
          as List<Object?>;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final family = entry['family']! as String;
    if (family.contains('lucide') && !family.endsWith('/Lucide')) continue;
    final loader = FontLoader(family);
    for (final font
        in (entry['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

void _surface(WidgetTester tester, Size size, EdgeInsets safe) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(
      left: safe.left,
      top: safe.top,
      right: safe.right,
      bottom: safe.bottom,
    );
}

class PreviewStage extends StatelessWidget {
  const PreviewStage({super.key, required this.text, required this.anchor});

  final CatalogText text;

  final GlobalKey anchor;

  @override
  Widget build(BuildContext context) => BoardPushedScreen(
    title: text.paper,
    onBack: () {},
    actions: [
      ChromeButton(
        key: anchor,
        tooltip: text.more,
        icon: LucideIcons.ellipsis,
        onPressed: () {},
      ),
    ],
    body: Builder(
      builder: (context) => ListView(
        padding: EdgeInsets.fromLTRB(
          BoardMetrics.screenMargin(MediaQuery.sizeOf(context).width),
          MediaQuery.paddingOf(context).top,
          BoardMetrics.screenMargin(MediaQuery.sizeOf(context).width),
          BoardSpace.xl,
        ),
        children: [
          GroupedSection(
            header: text.paper,
            footer: text.footer,
            children: [
              GroupedRow(
                title: text.paperStyle,
                icon: LucideIcons.fileText,
                iconColor: const Color(0xFF007AFF),
                value: text.lined,
                chevron: true,
                onTap: () {},
              ),
              GroupedRow(
                title: text.pageSize,
                icon: LucideIcons.ruler,
                iconColor: const Color(0xFF5856D6),
                value: 'A4',
                chevron: true,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: BoardSpace.xl),
          GroupedSection(
            children: [
              GroupedRow(
                title: text.deleteNotebook,
                destructive: true,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> writePreviewPng(
  WidgetTester tester,
  GlobalKey boundary,
  String name,
) => tester.runAsync(() async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await render.toImage(pixelRatio: _pixelRatio);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File('$previewDir/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
  image.dispose();
});

Future<void> shoot(
  WidgetTester tester, {
  required String name,
  required Size size,
  required Widget Function(GlobalKey anchor) screen,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  BoardDensity density = BoardDensity.touch,
  EdgeInsets safe = phoneSafe,
  Future<void> Function(BuildContext context, GlobalKey anchor)? open,
  bool fullHeight = false,
}) async {
  _surface(tester, size, safe);
  addTearDown(tester.view.reset);
  final hardShadows = debugDisableShadows;
  debugDisableShadows = false;
  try {
    await _shootShadowed(
      tester,
      name: name,
      size: size,
      screen: screen,
      brightness: brightness,
      locale: locale,
      density: density,
      safe: safe,
      open: open,
      fullHeight: fullHeight,
    );
  } finally {
    debugDisableShadows = hardShadows;
  }
}

Future<void> _shootShadowed(
  WidgetTester tester, {
  required String name,
  required Size size,
  required Widget Function(GlobalKey anchor) screen,
  required Brightness brightness,
  required Locale locale,
  required BoardDensity density,
  required EdgeInsets safe,
  required Future<void> Function(BuildContext context, GlobalKey anchor)? open,
  required bool fullHeight,
}) async {
  await tester.runAsync(loadPreviewFonts);
  final boundary = GlobalKey();
  final anchor = GlobalKey();
  final inside = GlobalKey();
  Widget app() => RepaintBoundary(
    key: boundary,
    child: host(
      BoardDensityScope(
        initial: density,
        child: BoardNoticeHost(
          child: KeyedSubtree(key: inside, child: screen(anchor)),
        ),
      ),
      locale: locale,
      brightness: brightness,
    ),
  );
  Future<void> settle() async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  await tester.pumpWidget(app());
  await settle();
  if (fullHeight) {
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    final tall = Size(size.width, size.height + position.maxScrollExtent);
    _surface(tester, tall, safe);
    await settle();
  }
  final run = open;
  if (run != null) {
    await run(inside.currentContext!, anchor);
    await settle();
  }
  await writePreviewPng(tester, boundary, name);
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpWidget(const SizedBox());
}

Future<void> writeContactSheet(
  WidgetTester tester,
  String name,
  List<String> names, {
  Color background = const Color(0xFF8E8E93),
}) => tester.runAsync(() async {
  const columns = 3;
  const gap = 10.0;
  final tile = phoneSize * _pixelRatio;
  final rows = (names.length / columns).ceil();
  final width = columns * tile.width + (columns + 1) * gap;
  final height = rows * tile.height + (rows + 1) * gap;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Rect.fromLTWH(0, 0, width, height), Paint()..color = background);
  for (var i = 0; i < names.length; i++) {
    final bytes = File('$previewDir/${names[i]}.png').readAsBytesSync();
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    final src = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble().clamp(0, tile.height),
    );
    final at = Offset(
      gap + (i % columns) * (tile.width + gap),
      gap + (i ~/ columns) * (tile.height + gap),
    );
    canvas.drawImageRect(image, src, at & src.size, Paint());
    image.dispose();
    codec.dispose();
  }
  final picture = recorder.endRecording();
  final sheet = await picture.toImage(width.round(), height.round());
  final png = await sheet.toByteData(format: ui.ImageByteFormat.png);
  File('$previewDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  sheet.dispose();
  picture.dispose();
});
