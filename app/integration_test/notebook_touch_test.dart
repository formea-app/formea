import 'package:board_app/app/app_services.dart';
import 'package:board_app/app/boards_app.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> _wait(WidgetTester tester, int ms) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 16));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 16)),
    );
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await _wait(tester, 400);
  // ignore: avoid_print
  print('SHOT $name');
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  await _wait(tester, 50);
}

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _tapKey(WidgetTester tester, String k) async {
  expect(_key(k), findsWidgets, reason: 'looking for $k');
  await tester.tap(_key(k).first);
  await _wait(tester, 500);
}

Future<void> _stroke(WidgetTester tester, List<Offset> points) async {
  final g = await tester.startGesture(
    points.first,
    kind: PointerDeviceKind.stylus,
  );
  await _wait(tester, 40);
  for (var i = 1; i < points.length; i++) {
    const steps = 8;
    for (var s = 1; s <= steps; s++) {
      await g.moveTo(Offset.lerp(points[i - 1], points[i], s / steps)!);
      await _wait(tester, 16);
    }
  }
  await g.up();
  await _wait(tester, 300);
}

int _ink(ShellController shell) =>
    shell.active!.document.allNodes.whereType<InkNode>().length;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a notebook written, cleared and restored with touches', (
    tester,
  ) async {
    BoardFonts.registerLicenses();
    await tester.runAsync(BoardFonts.load);
    final services = (await tester.runAsync(AppServices.platform))!;
    final shell = ShellController(services);
    await tester.pumpWidget(BoardsApp(services: services, shell: shell));
    await _wait(tester, 600);

    await _tapKey(tester, 'home:new:notebook');
    await _shot(tester, 'n01_new_notebook');
    await tester.scrollUntilVisible(
      _key('notebook:paper:ruled.narrow'),
      80,
      scrollable: find
          .descendant(
            of: _key('notebook:scroll'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await _wait(tester, 300);
    await _tapKey(tester, 'notebook:paper:ruled.narrow');
    await _shot(tester, 'n02_paper_chosen');
    await _tapKey(tester, 'notebook:create');
    await _wait(tester, 800);
    await _shot(tester, 'n03_open');
    expect(shell.active, isNotNull);
    final page = shell.active!.controller;
    expect((page.document.node(page.pageId)! as PageNode).paperSize, isNotNull);

    final view = tester.getRect(find.byType(BoardView));
    final mid = view.center;
    await _stroke(tester, [
      mid + const Offset(-90, -60),
      mid + const Offset(-30, -100),
      mid + const Offset(30, -60),
      mid + const Offset(90, -100),
    ]);
    await _stroke(tester, [
      mid + const Offset(-90, 20),
      mid + const Offset(90, 20),
    ]);
    await _shot(tester, 'n04_written');
    expect(_ink(shell), 2);

    await _tapKey(tester, 'dock:tool.eraser');
    await _shot(tester, 'n05_eraser');
    await _tapKey(tester, 'eraser:clearPage');
    await _shot(tester, 'n06_warning');
    expect(_ink(shell), 2);
    await tester.tap(find.text('Clear page').last);
    await _wait(tester, 600);
    await _shot(tester, 'n07_cleared');
    expect(_ink(shell), 0);

    await _tapKey(tester, 'notice:action');
    await _shot(tester, 'n08_restored');
    expect(_ink(shell), 2);

    await _tapKey(tester, 'topbar:menu');
    await _shot(tester, 'n09_menu');
    await _tapKey(tester, 'menu:paper');
    await _shot(tester, 'n10_change_paper');
  });
}
