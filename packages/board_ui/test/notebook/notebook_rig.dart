library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

EditorController notebookController({int pages = 3, String paper = 'dots'}) {
  final c = makeController(profile: BoardProfile.notebook);
  c.run('page.setPaper', {K.paperW: 595.28, K.paperH: 841.89, K.paper: paper});
  for (var i = 1; i < pages; i++) {
    c.run('page.add');
  }
  if (pages > 1) c.run('page.goTo', 0);
  return c;
}

PageNode currentPage(EditorController c) =>
    c.document.node(c.pageId)! as PageNode;

Future<void> pumpOpener(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  EdgeInsets safeArea = EdgeInsets.zero,
  BoardDensity density = BoardDensity.touch,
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
  await tester.pumpWidget(
    host(
      BoardDensityScope(
        initial: density,
        child: Align(
          alignment: Alignment.topLeft,
          child: Builder(
            builder: (context) => TextButton(
              key: const ValueKey('open'),
              onPressed: () => open(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      locale: locale,
      brightness: brightness,
    ),
  );
}

Future<void> openSurface(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('open')));
  await tester.pumpAndSettle();
}

Future<void> scrollAndTap(
  WidgetTester tester,
  Finder finder, {
  String scrollKey = 'notebook:scroll',
}) async {
  final scrollable = find
      .descendant(
        of: find.byKey(ValueKey(scrollKey)),
        matching: find.byType(Scrollable),
      )
      .first;
  if (finder.hitTestable().evaluate().isEmpty) {
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
  }
  await tester.scrollUntilVisible(finder, 120, scrollable: scrollable);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
