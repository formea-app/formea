import 'dart:async';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/app/boards_app.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart' show frames;
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/preview.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  for (final (name, size, language, dark, platform) in [
    ('phone320', const Size(320, 640), 'de', true, TargetPlatform.iOS),
    ('phone390', const Size(390, 844), 'es', false, TargetPlatform.iOS),
    ('tablet', const Size(820, 1180), 'en', true, TargetPlatform.android),
    ('desktop', const Size(1280, 800), 'es', false, TargetPlatform.macOS),
  ]) {
    testWidgets(
      'every document leaves in one file and comes back: $name',
      variant: TargetPlatformVariant.only(platform),
      (tester) async {
        setPreviewWindow(tester, size, phone: size.width < 700);
        await tester.runAsync(loadAppFonts);
        final boundary = GlobalKey();

        Future<(AppServices, ShellController)> open(FakeDialogs dialogs) async {
          final services = await memoryServices(dialogs: dialogs);
          await services.settings.update(
            (s) => s.copyWith(
              languageCode: (value: language),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            ),
          );
          final shell = ShellController(services);
          addTearDown(shell.dispose);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: BoardsApp(
                key: UniqueKey(),
                services: services,
                shell: shell,
              ),
            ),
          );
          await frames(tester, 20);
          return (services, shell);
        }

        Future<void> shot(String what) async {
          if (previewDir == null) return;
          await writeShot(
            tester,
            boundary,
            'backup_${what}_${name}_${dark ? 'dark' : 'light'}_$language',
          );
        }

        Future<void> settings(ShellController shell) async {
          unawaited(shell.prompts!.showSettings());
          await frames(tester, 20);
          await tester.dragUntilVisible(
            _key('settings:restore'),
            find.byType(ListView).last,
            const Offset(0, -120),
          );
          await Scrollable.ensureVisible(
            tester.element(_key('settings:backup')),
            alignment: 0.3,
          );
          await frames(tester, 20);
        }

        final dialogs = FakeDialogs();
        final (old, shell) = await open(dialogs);
        for (final title in ['Física', 'Química']) {
          shell.newDocument(profile: BoardProfile.notebook)
            ..rename(title)
            ..controller.insertShape('basic.rect');
        }
        await settings(shell);
        await shot('settings');
        expect(old.library.documents.length, lessThan(2));
        shell.activate(null);
        await tester.tap(_key('settings:backup'));
        await frames(tester, 20);
        final (fileName, bytes, kind) = dialogs.exports.single;
        expect(fileName, startsWith('Formea 20'));
        expect(kind, FileKind.zip);
        expect(find.byType(BoardAlert<void>), findsOneWidget);
        await shot('saved');

        final there = FakeDialogs()
          ..zips = [PickedFile(name: 'x.zip', bytes: bytes)];
        final (now, other) = await open(there);
        await settings(other);
        await tester.tap(_key('settings:restore'));
        await frames(tester, 20);
        await shot('restored');
        expect(
          {for (final e in now.library.documents) e.title},
          {'Física', 'Química'},
        );
        await tester.tap(
          find.descendant(
            of: find.byType(BoardAlert<void>),
            matching: find.byType(BoardButton),
          ),
        );
        await frames(tester, 20);

        there.zips = [PickedFile(name: 'notes.zip', bytes: Uint8List(400))];
        await tester.tap(_key('settings:restore'));
        await frames(tester, 20);
        expect(find.textContaining('notes.zip'), findsOneWidget);
        await shot('refused');
        expect(now.library.documents, hasLength(2));
      },
    );
  }
}
