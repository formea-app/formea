import 'package:board_editor/board_editor.dart' show EditorController;
import 'package:board_ui/board_ui.dart' show BoardDensity;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../design/support/preview_shoot.dart';
import 'support/preview_scenes.dart';
import 'support/workspace_shot.dart';

void _pages(EditorController c, bool es, int count) {
  final names = es
      ? ['Contexto', 'Contenedores', 'Red', 'Despliegue']
      : ['Context', 'Containers', 'Network', 'Deployment'];
  c.run('page.rename', names.first);
  for (var i = 1; i < count; i++) {
    c.run('page.add');
    if (i < names.length) c.run('page.rename', names[i]);
  }
  c.run('page.goTo', 0);
}

Finder _tab(EditorController c) =>
    find.byKey(ValueKey('pageTab:${c.pageId.value}'));

typedef _Act =
    Future<void> Function(WidgetTester t, EditorController c, BoardDensity d);

Future<void> _openMenu(WidgetTester t, EditorController c, BoardDensity d) =>
    d.isTouch ? t.tap(_tab(c)) : tapKey(t, 'pageTabs:menu');

Future<void> _rename(WidgetTester t, EditorController c, BoardDensity d) async {
  await _openMenu(t, c, d);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
  await tapKey(t, 'pageTab:rename');
  if (!d.isTouch) return;
  final height = t.view.physicalSize.height > 1000 ? 400.0 : 300.0;
  t.view.viewInsets = FakeViewPadding(bottom: height);
  addTearDown(t.view.resetViewInsets);
  await t.pump();
}

final List<({String what, int count, _Act act})> _shots = [
  (what: 'page_tabs', count: 4, act: (t, c, d) async {}),
  (what: 'page_tabs_menu', count: 4, act: _openMenu),
  (what: 'page_tabs_rename', count: 4, act: _rename),
  (
    what: 'page_tabs_many',
    count: 12,
    act: (t, c, d) async => c.run('page.goTo', 6),
  ),
];

void main() {
  final skip = previewDir == null;
  const themes = [(Brightness.light, 'en'), (Brightness.dark, 'es')];
  for (final (brightness, language) in themes) {
    for (final shot in _shots) {
      for (final device in [smallPhone, narrowPhone, phone, tablet, desktop]) {
        final name = shotName(shot.what, device, brightness, language);
        testWidgets(name, skip: skip, (tester) async {
          await shootWorkspace(
            tester,
            name: name,
            scene: PreviewScene.diagram,
            device: device,
            brightness: brightness,
            language: language,
            select: false,
            prepare: (c) => _pages(c, language == 'es', shot.count),
            open: (t, c) => shot.act(t, c, device.density),
          );
        });
      }
    }
  }
}
