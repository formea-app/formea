library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const EditorSettings quietSettings = EditorSettings(
  showGrid: false,
  centerGuides: false,
  edgeGuides: false,
  spacingGuides: false,
  sizeGuides: false,
);

EditorController makeController({
  BoardProfile profile = BoardProfile.board,
  EditorSettings settings = quietSettings,
}) {
  final c = EditorController(
    document: Document.blank(profile: profile, ids: SequentialIdGenerator()),
    shapes: StandardShapes.registry(),
    textMeasurer: const FakeTextMeasurer(),
    ids: SequentialIdGenerator(prefix: 'e'),
    settings: settings,
  );
  c.viewportSize = const Vec2(1000, 800);
  return c;
}

const List<Locale> testLocales = [Locale('en'), Locale('es')];

Widget host(
  Widget child, {
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: boardThemeData(brightness),
  scrollBehavior: const BoardScrollBehavior(),
  locale: locale,
  localizationsDelegates: BoardL10n.localizationsDelegates,
  supportedLocales: BoardL10n.supportedLocales,
  home: Material(child: child),
);

Widget hostCentered(
  Widget child, {
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
}) => host(
  Center(child: child),
  locale: locale,
  brightness: brightness,
);

void setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

BoardL10n l10nOf(String locale) => lookupBoardL10n(Locale(locale));

NodeId addRect(EditorController c, {Vec2 center = const Vec2(300, 300)}) =>
    c.insertShape('basic.rect', center: center);

class FakeCanvas extends StatelessWidget {
  const FakeCanvas({super.key});

  @override
  Widget build(BuildContext context) =>
      const ColoredBox(key: ValueKey('fake-canvas'), color: Color(0xFFFFFFFF));
}

void useTestClock(WidgetTester tester) {
  DoubleClick.clock = () => tester.binding.clock.now();
  addTearDown(() => DoubleClick.clock = DateTime.now);
}
