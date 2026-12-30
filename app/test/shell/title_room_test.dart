import 'package:board_app/app/boards_app.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart' hide RichText;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart' show frames;
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/preview.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  const title = 'Diagrama de red';
  const phones = [
    (Size(320, 568), 8),
    (Size(360, 740), 8),
    (Size(390, 844), title.length),
  ];

  for (final (size, letters) in phones) {
    for (final profile in const [BoardProfile.diagram, BoardProfile.notebook]) {
      final where = 'phone${size.width.toInt()}_${profile.name}';
      testWidgets(
        '$letters characters of the title: $where',
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        (tester) async {
          setPreviewWindow(tester, size, phone: true);
          final account = FakeCloud().account();
          await account.restore();
          final services = await memoryServices(
            cloud: account,
            plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
          );
          final dark = profile == BoardProfile.notebook;
          await services.settings.update(
            (s) => s.copyWith(
              languageCode: (value: 'es'),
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
          shell.newDocument(profile: profile).controller.apply([
            UpdateOp(NodeId.root, const {K.title: title}),
          ], label: 'Name');
          await frames(tester, 20);

          final shown = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: _key('workspace:title'),
              matching: find.byType(RichText),
            ),
          );
          final wanted = TextPainter(
            text: TextSpan(
              text: letters == title.length
                  ? title
                  : '${title.substring(0, letters)}…',
              style: shown.text.style,
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          expect(shown.size.width, greaterThanOrEqualTo(wanted.width));
          wanted.dispose();
          if (previewDir != null) {
            await writeShot(tester, boundary, 'title_room_$where');
          }

          expect(_key('topbar:insert'), findsNothing);
          await tester.tap(_key('topbar:menu'));
          await frames(tester, 20);
          expect(_key('menu:insert'), findsOneWidget);
          if (previewDir != null) {
            await writeShot(tester, boundary, 'title_room_menu_$where');
          }
          await tester.tap(_key('menu:insert'));
          await frames(tester, 20);
          expect(find.byType(InsertMenu), findsOneWidget);
        },
      );
    }
  }

  for (final width in const [360.0, 390.0]) {
    testWidgets(
      'a short title is whole at ${width.toInt()}, in every language',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        setPreviewWindow(tester, Size(width, 800), phone: true);
        final account = FakeCloud().account();
        await account.restore();
        final services = await memoryServices(
          cloud: account,
          plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
        );
        await tester.runAsync(loadAppFonts);
        final shell = ShellController(services);
        addTearDown(shell.dispose);
        await tester.pumpWidget(BoardsApp(services: services, shell: shell));
        await frames(tester, 20);
        final session = shell.newDocument(profile: BoardProfile.notebook);

        void expectWhole(String title, String where) {
          final shown = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: _key('workspace:title'),
              matching: find.byType(RichText),
            ),
          );
          expect(shown.text.toPlainText(), title, reason: where);
          expect(shown.didExceedMaxLines, isFalse, reason: where);
          expect(
            shown.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(shown.size.width + 0.01),
            reason: where,
          );
          expect(tester.takeException(), isNull, reason: where);
        }

        for (final locale in AppL10n.supportedLocales) {
          final code = locale.scriptCode == null
              ? locale.languageCode
              : '${locale.languageCode}_${locale.scriptCode}';
          await services.settings.update(
            (s) => s.copyWith(languageCode: (value: code)),
          );
          await frames(tester, 20);
          expectWhole(lookupAppL10n(locale).untitled, code);
        }
        for (final title in const ['Physics', 'Física II', 'Mathe']) {
          session.controller.apply([
            UpdateOp(NodeId.root, {K.title: title}),
          ], label: 'Name');
          await frames(tester, 20);
          expectWhole(title, title);
        }
        session.controller.apply([
          UpdateOp(NodeId.root, const {K.title: 'A'}),
        ], label: 'Name');
        await frames(tester, 20);
        expect(
          _key('topbar:insert'),
          width < insertInBarMin ? findsNothing : findsOneWidget,
        );
      },
    );
  }
}
