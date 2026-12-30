import 'package:board_app/app/boards_app.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart' show frames;
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/preview.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  const sizes = {
    'phone320': Size(320, 640),
    'phone390': Size(390, 844),
    'tablet': Size(820, 1180),
    'desktop': Size(1280, 800),
  };
  final button = _key('canvas:backToContent');

  for (final (MapEntry(key: name, value: size), language, dark) in [
    for (final e in sizes.entries) ...[(e, 'en', false), (e, 'es', true)],
  ]) {
    testWidgets(
      'far from the drawing one tap comes back: $name $language',
      variant: TargetPlatformVariant.only(
        name == 'desktop' ? TargetPlatform.macOS : TargetPlatform.iOS,
      ),
      (tester) async {
        setPreviewWindow(tester, size, phone: size.width < 700);
        final account = FakeCloud().account();
        await account.restore();
        final services = await memoryServices(
          cloud: account,
          plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
        );
        await services.settings.update(
          (s) => s.copyWith(
            languageCode: (value: language),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          ),
        );
        await tester.runAsync(loadAppFonts);
        final shell = ShellController(services);
        addTearDown(shell.dispose);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: BoardsApp(services: services, shell: shell),
          ),
        );
        await frames(tester, 20);
        final c = shell.newDocument(profile: BoardProfile.board).controller;
        await frames(tester, 20);
        expect(button, findsNothing, reason: 'nothing is drawn yet');

        c
          ..insertShape('basic.rect', w: 160, h: 90)
          ..select(const []);
        await frames(tester, 20);
        expect(button, findsNothing, reason: 'the drawing is in sight');

        c.camera = c.camera.panBy(const Vec2(5000, -3000));
        await frames(tester, 20);
        final rect = tester.getRect(button);
        expect(rect.left, greaterThanOrEqualTo(8));
        expect(rect.right, lessThanOrEqualTo(size.width - 8));
        expect(rect.height, greaterThanOrEqualTo(28));
        for (final other in [
          find.byType(ZoomPill),
          find.byType(ToolDock),
          _key('workspace:feedback'),
        ]) {
          expect(other, findsOneWidget);
          for (final e in other.evaluate()) {
            final box = e.renderObject! as RenderBox;
            final r = box.localToGlobal(Offset.zero) & box.size;
            expect(r.overlaps(rect), isFalse, reason: '${e.widget}');
          }
        }
        if (previewDir != null) {
          await writeShot(
            tester,
            boundary,
            'back_to_content_${name}_${dark ? 'dark' : 'light'}_$language',
          );
        }

        await tester.tap(button);
        await frames(tester, 20);
        expect(button, findsNothing);
        expect(c.scene.nodesInRect(c.pageId, c.visibleRect), hasLength(1));
      },
    );
  }

  testWidgets('what is hidden, erased or being written brings no button', (
    tester,
  ) async {
    setPreviewWindow(tester, sizes['phone390']!, phone: true);
    final shell = ShellController(await memoryServices());
    addTearDown(shell.dispose);
    await tester.pumpWidget(BoardsApp(services: shell.services, shell: shell));
    await frames(tester, 20);
    final c = shell.newDocument(profile: BoardProfile.board).controller;
    final id = c.insertShape('basic.rect', w: 160, h: 90);
    c
      ..select(const [])
      ..camera = c.camera.panBy(const Vec2(5000, 0));
    await frames(tester, 20);
    expect(button, findsOneWidget);

    c.apply([
      UpdateOp(id, const {'hidden': true}),
    ], label: 'Hide');
    await frames(tester, 20);
    expect(button, findsNothing, reason: 'hidden');
    c.undo();
    await frames(tester, 20);
    expect(button, findsOneWidget);

    c.insertShape('basic.ellipse', w: 40, h: 40);
    await frames(tester, 20);
    expect(button, findsNothing, reason: 'something new in sight');
    c.undo();
    await frames(tester, 20);
    expect(button, findsOneWidget);
  });

  testWidgets('the sheets of a notebook never bring it', (tester) async {
    setPreviewWindow(tester, sizes['phone390']!, phone: true);
    final shell = ShellController(await memoryServices());
    addTearDown(shell.dispose);
    await tester.pumpWidget(BoardsApp(services: shell.services, shell: shell));
    await frames(tester, 20);
    final c = shell.newDocument(profile: BoardProfile.notebook).controller
      ..insertShape('basic.rect')
      ..select(const [])
      ..run('page.add');
    await frames(tester, 30);
    expect(c.strip, isNotNull);
    expect(button, findsNothing);
  });
}
