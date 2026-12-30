import 'package:board_core/board_core.dart' show Vec2;
import 'package:board_editor/board_editor.dart'
    show Camera, EditorController, PointerInput, PointerPhase, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../design/support/preview_shoot.dart';
import 'support/preview_scenes.dart';
import 'support/workspace_shot.dart';

typedef _Shot = ({
  String what,
  PreviewScene scene,
  bool select,
  Future<void> Function(WidgetTester tester)? open,
  void Function(EditorController c)? act,
  bool pack,
  bool end,
});

_Shot _shot(
  String what,
  PreviewScene scene, {
  bool select = true,
  Future<void> Function(WidgetTester tester)? open,
  void Function(EditorController c)? act,
  bool pack = false,
  bool end = false,
}) => (
  what: what,
  scene: scene,
  select: select,
  open: open,
  act: act,
  pack: pack,
  end: end,
);

void _longPress(EditorController c, Vec2 page) {
  for (final phase in [PointerPhase.down, PointerPhase.up]) {
    c.pointer(
      PointerInput(
        pointer: 9,
        phase: phase,
        position: c.camera.toScreen(page),
        buttons: phase == PointerPhase.down ? kSecondaryButton : 0,
      ),
    );
  }
}

Future<void> _menu(WidgetTester tester, String row) async {
  await tapKey(tester, 'topbar:menu');
  await tapKey(tester, row);
}

final _Shot _boardEraser = _shot(
  'board_eraser',
  PreviewScene.board,
  select: false,
  open: (t) => tapKey(t, 'dock:tool.eraser'),
);

final List<_Shot> _phoneShots = [
  _shot('notebook_rest', PreviewScene.notebook),
  _shot('notebook_end', PreviewScene.notebook, end: true),
  _shot(
    'notebook_pages',
    PreviewScene.notebook,
    open: (t) => tapKey(t, 'pagePill'),
  ),
  _shot(
    'notebook_add_page',
    PreviewScene.notebook,
    open: (t) => _menu(t, 'menu:addPage'),
  ),
  _shot('board_selection', PreviewScene.board),
  _shot('board_more', PreviewScene.board, open: (t) => tapKey(t, 'bar:more')),
  _boardEraser,
  _shot(
    'board_insert',
    PreviewScene.board,
    select: false,
    open: (t) => tapKey(t, 'topbar:insert'),
  ),
  _shot('diagram_selection', PreviewScene.diagram),
  _shot(
    'diagram_library',
    PreviewScene.diagram,
    select: false,
    pack: true,
    open: (t) => _menu(t, 'menu:library'),
  ),
  _shot(
    'diagram_inspector',
    PreviewScene.diagram,
    open: (t) => _menu(t, 'menu:inspector'),
  ),
  _shot('sketch_pen', PreviewScene.sketch),
  _shot('board_text', PreviewScene.board, act: (c) => c.run('edit.editText')),
  _shot(
    'diagram_touch_menu',
    PreviewScene.diagram,
    select: false,
    act: (c) => _longPress(c, const Vec2(540, 540)),
  ),
];

final List<(PreviewDevice, _Shot, Brightness, String)> _otherShots = [
  (
    smallPhone,
    _shot('notebook_rest', PreviewScene.notebook),
    Brightness.light,
    'es',
  ),
  (
    smallPhone,
    _shot('board_selection', PreviewScene.board),
    Brightness.light,
    'es',
  ),
  (smallPhone, _boardEraser, Brightness.light, 'es'),
  (desktop, _boardEraser, Brightness.light, 'es'),
  (
    smallPhone,
    _shot('diagram_selection', PreviewScene.diagram),
    Brightness.dark,
    'en',
  ),
  (
    tablet,
    _shot('notebook_rest', PreviewScene.notebook),
    Brightness.light,
    'en',
  ),
  (
    tablet,
    _shot(
      'diagram_inspector',
      PreviewScene.diagram,
      open: (t) => tapKey(t, 'topbar:inspector'),
    ),
    Brightness.light,
    'es',
  ),
  for (final (b, l) in [(Brightness.light, 'es'), (Brightness.dark, 'en')])
    (
      smallPhone,
      _shot(
        'diagram_library',
        PreviewScene.diagram,
        open: (t) => _menu(t, 'menu:library'),
      ),
      b,
      l,
    ),
  (
    tablet,
    _shot(
      'diagram_library',
      PreviewScene.diagram,
      pack: true,
      open: (t) => tapKey(t, 'topbar:library'),
    ),
    Brightness.dark,
    'en',
  ),
  (
    desktop,
    _shot(
      'diagram_inspector',
      PreviewScene.diagram,
      pack: true,
      open: (t) => tapKey(t, 'topbar:inspector'),
    ),
    Brightness.light,
    'en',
  ),
  (
    desktop,
    _shot('board_selection', PreviewScene.board),
    Brightness.dark,
    'es',
  ),
];

Future<void> _take(
  WidgetTester tester,
  PreviewDevice device,
  _Shot shot,
  Brightness brightness,
  String language,
) => shootWorkspace(
  tester,
  name: shotName(shot.what, device, brightness, language),
  scene: shot.scene,
  device: device,
  brightness: brightness,
  language: language,
  select: shot.select,
  prepare: shot.pack ? addKubernetesPack : null,
  open: (tester, c) async {
    if (shot.end) {
      c.camera = Camera(
        origin: Vec2(c.camera.origin.x, 1e9),
        zoom: c.camera.zoom,
      );
    }
    shot.act?.call(c);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await shot.open?.call(tester);
  },
);

Widget _library(GlobalKey anchor) => SafeArea(
  child: Align(
    alignment: Alignment.topLeft,
    child: Builder(
      builder: (context) => BoardButton(
        key: anchor,
        label: 'New notebook',
        onPressed: () => showNewNotebookSheet(
          context,
          initial: const NotebookSetup(title: 'Biology, second term'),
        ),
      ),
    ),
  ),
);

void main() {
  final skip = previewDir == null;
  const themes = [(Brightness.light, 'en'), (Brightness.dark, 'es')];

  for (final shot in _phoneShots) {
    for (final (brightness, language) in themes) {
      testWidgets(
        '${shot.what}, phone, ${brightness.name}, $language',
        skip: skip,
        (tester) => _take(tester, phone, shot, brightness, language),
      );
    }
  }

  for (final (device, shot, brightness, language) in _otherShots) {
    testWidgets(
      '${shot.what}, ${device.name}, ${brightness.name}, $language',
      skip: skip,
      (tester) => _take(tester, device, shot, brightness, language),
    );
  }

  for (final (brightness, language, device, paper) in [
    for (final (b, l) in themes)
      for (final d in [smallPhone, phone])
        for (final p in [false, true]) (b, l, d, p),
  ]) {
    final what = paper ? 'new_notebook_paper' : 'new_notebook_cover';
    testWidgets('$what, ${device.name}, ${brightness.name}', skip: skip, (
      tester,
    ) async {
      await shoot(
        tester,
        name: shotName(what, device, brightness, language),
        size: device.size,
        brightness: brightness,
        locale: Locale(language),
        screen: _library,
        open: (context, anchor) async {
          await tester.tap(find.byKey(anchor));
          await tester.pumpAndSettle();
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          if (!paper) {
            await tester.tap(
              find.text(language == 'es' ? 'Portada' : 'Cover').last,
            );
            await tester.pumpAndSettle();
          }
        },
      );
    });
  }

  for (final (brightness, language) in themes) {
    testWidgets('contact sheet, ${brightness.name}', skip: skip, (
      tester,
    ) async {
      await writeContactSheet(tester, 'board_ui_sheet_${brightness.name}', [
        for (final shot in _phoneShots)
          shotName(shot.what, phone, brightness, language),
        shotName('new_notebook_cover', phone, brightness, language),
        shotName('new_notebook_paper', phone, brightness, language),
      ]);
    });
  }
}
