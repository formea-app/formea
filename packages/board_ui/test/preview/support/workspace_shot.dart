library;

import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../design/support/preview_shoot.dart';
import '../../support/harness.dart' show host;
import 'preview_scenes.dart';

typedef PreviewDevice = ({
  String name,
  Size size,
  EdgeInsets safe,
  BoardDensity density,
});

const PreviewDevice smallPhone = (
  name: 'phone320',
  size: Size(320, 640),
  safe: EdgeInsets.only(top: 20, bottom: 0),
  density: BoardDensity.touch,
);

const PreviewDevice narrowPhone = (
  name: 'phone360',
  size: Size(360, 740),
  safe: EdgeInsets.only(top: 24),
  density: BoardDensity.touch,
);

const PreviewDevice phone = (
  name: 'phone',
  size: Size(390, 844),
  safe: EdgeInsets.only(top: 47, bottom: 34),
  density: BoardDensity.touch,
);

const PreviewDevice tablet = (
  name: 'tablet',
  size: Size(820, 1180),
  safe: EdgeInsets.only(top: 24, bottom: 20),
  density: BoardDensity.touch,
);

const PreviewDevice desktop = (
  name: 'mouse',
  size: Size(1280, 800),
  safe: EdgeInsets.zero,
  density: BoardDensity.mouse,
);

String shotName(
  String what,
  PreviewDevice device,
  Brightness brightness,
  String language,
) => '${what}_${device.name}_${brightness.name}_$language';

Future<void> shootWorkspace(
  WidgetTester tester, {
  required String name,
  required PreviewScene scene,
  required PreviewDevice device,
  Brightness brightness = Brightness.light,
  String language = 'en',
  bool select = true,
  Widget? phoneCorner,
  void Function(EditorController c)? prepare,
  Future<void> Function(WidgetTester tester, EditorController c)? open,
}) async {
  tester.view
    ..physicalSize = device.size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(
      left: device.safe.left,
      top: device.safe.top,
      right: device.safe.right,
      bottom: device.safe.bottom,
    );
  addTearDown(tester.view.reset);
  final hardShadows = debugDisableShadows;
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = hardShadows);
  await tester.runAsync(loadPreviewFonts);
  final es = language == 'es';
  final c = previewController(scene, spanish: es, select: select);
  prepare?.call(c);
  final boundary = GlobalKey();
  final title = switch (scene) {
    PreviewScene.diagram => es ? 'Flujo de pedidos' : 'Order flow',
    PreviewScene.board => es ? 'Lanzamiento de primavera' : 'Spring launch',
    PreviewScene.sketch => es ? 'Bocetos' : 'Sketches',
    PreviewScene.notebook => es ? 'Física' : 'Physics',
  };
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: host(
        BoardNoticeHost(
          child: BoardWorkspace(
            controller: c,
            canvasBuilder: (context, hooks) => BoardView(
              controller: c,
              theme: hooks.theme,
              obscuredBottom: hooks.obscuredBottom,
            ),
            initialDensity: device.density,
            leading: const Icon(LucideIcons.chevronLeft, size: 22),
            title: Text(title),
            phoneCornerAbove: phoneCorner,
          ),
        ),
        locale: Locale(language),
        brightness: brightness,
      ),
    ),
  );
  await tester.pump();
  if (scene != PreviewScene.notebook) {
    final selected = c.selection.ids.toList();
    c.run('view.zoomToFit');
    c.select(selected);
  }
  await _idle(tester);
  if (open != null) {
    await open(tester, c);
    await _idle(tester);
  }
  await writePreviewPng(tester, boundary, name);
  await tester.pumpWidget(const SizedBox());
  c.dispose();
  debugDisableShadows = hardShadows;
}

Future<void> _idle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
