import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart' hide RichText;
import 'package:board_core/board_core.dart' as core show RichText;
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../support/harness.dart' show host;

final String? _dir = Platform.environment['BOARD_PREVIEW_DIR'];

const Size _phone = Size(390, 844);
const EdgeInsets _phoneSafeArea = EdgeInsets.only(top: 47, bottom: 34);
const Size _tablet = Size(820, 1180);
const EdgeInsets _tabletSafeArea = EdgeInsets.only(top: 24, bottom: 20);

Future<void> _loadFonts() async {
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

Map<String, Object?> _text(String s) => {
  K.text: core.RichText.plain(s).toJson(),
};

EditorController _notebook() {
  EditorController make(Document doc, String prefix) => EditorController(
    document: doc,
    shapes: StandardShapes.registry(),
    textMeasurer: FlutterTextMeasurer(),
    ids: SequentialIdGenerator(prefix: prefix),
    settings: const EditorSettings(),
  );
  final seed = make(
    notebookDocument(
      title: 'Physics',
      paper: 'ruled.wide',
      ids: SequentialIdGenerator(),
    ),
    'e',
  );
  const titles = [
    'Lecture 3: forces and motion',
    "Newton's three laws",
    'Questions for Friday',
  ];
  for (var i = 0; i < titles.length; i++) {
    if (i > 0) seed.run('page.add');
    seed
      ..insertShape(
        'basic.text',
        center: const Vec2(297, 52),
        w: 480,
        props: _text(titles[i]),
      )
      ..insertShape(
        'note.sticky',
        center: Vec2(400, 320 + 40.0 * i),
        props: _text('Ask about eq. ${i + 3}'),
      )
      ..insertShape(
        'basic.text',
        center: const Vec2(297, 800),
        w: 480,
        props: _text('Last line of page ${i + 1}'),
      );
  }
  seed.select(const []);
  final doc = seed.document;
  seed.dispose();
  return make(doc, 'f');
}

Widget _workspace(EditorController c) => BoardWorkspace(
  controller: c,
  canvas: BoardView(controller: c, theme: BoardTheme.canvas),
  initialDensity: BoardDensity.touch,
  leading: const Padding(
    padding: EdgeInsets.symmetric(horizontal: 8),
    child: Icon(LucideIcons.chevronLeft, size: 20),
  ),
  title: const Text('Physics'),
);

Future<void> _shoot(
  WidgetTester tester, {
  required String name,
  required Size size,
  required EdgeInsets safeArea,
  void Function(EditorController c)? then,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(
      left: safeArea.left,
      top: safeArea.top,
      right: safeArea.right,
      bottom: safeArea.bottom,
    );
  addTearDown(tester.view.reset);
  await tester.runAsync(_loadFonts);
  final c = _notebook();
  final boundary = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(key: boundary, child: host(_workspace(c))),
  );
  await tester.pumpAndSettle();
  then?.call(c);
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
  await tester.pumpWidget(const SizedBox());
  c.dispose();
}

void main() {
  final skip = _dir == null;

  testWidgets('notebook at rest, tablet', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'notebook_rest_tablet',
      size: _tablet,
      safeArea: _tabletSafeArea,
    );
  });

  testWidgets('notebook at rest, phone', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'notebook_rest_phone',
      size: _phone,
      safeArea: _phoneSafeArea,
    );
  });

  testWidgets('notebook at its end, phone', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'notebook_end_phone',
      size: _phone,
      safeArea: _phoneSafeArea,
      then: (c) => c.camera = Camera(
        origin: Vec2(c.camera.origin.x, 1e9),
        zoom: c.camera.zoom,
      ),
    );
  });
}
