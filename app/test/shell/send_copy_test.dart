import 'package:board_app/app/boards_app.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/platform/touch_dialogs.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart' show frames;
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/preview.dart';

final class _Share implements ShareBridge {
  final List<String> paths = [];

  @override
  Future<bool> shareFile(String path, {required String mimeType}) async {
    paths.add(path);
    return true;
  }
}

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  const sizes = {
    'phone320': Size(320, 640),
    'phone390': Size(390, 844),
    'tablet': Size(820, 1180),
  };
  for (final (MapEntry(key: name, value: size), language, dark) in [
    for (final e in sizes.entries) ...[(e, 'en', false), (e, 'es', true)],
  ]) {
    testWidgets(
      'a document leaves whole from its menu and from the library: '
      '$name $language',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        setPreviewWindow(tester, size, phone: size.width < 700);
        final staged = MemoryStorageFs(), share = _Share();
        final services = await memoryServices(
          dialogs: TouchFileDialogs(
            fs: staged,
            files: FileSelectorDialogs(staged),
            share: share,
            temporaryDirectory: () async => '/tmp',
          ),
        );
        await services.settings.update(
          (s) => s.copyWith(
            languageCode: (value: language),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          ),
        );
        if (previewDir != null) await tester.runAsync(loadAppFonts);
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
        final session = shell.newDocument(profile: BoardProfile.notebook)
          ..rename('Física 3/4');
        session.controller
          ..insertShape('elec.resistor')
          ..run('page.add')
          ..insertShape('basic.ellipse')
          ..select(const []);
        await frames(tester, 20);

        Future<void> shot(String what) async {
          if (previewDir == null) return;
          await writeShot(
            tester,
            boundary,
            'send_copy_${what}_${name}_${dark ? 'dark' : 'light'}_$language',
          );
        }

        Future<Document> sent() async =>
            BoardCodec.decode((await staged.read(share.paths.last))!).document;

        await tester.tap(_key('workspace:actions'));
        await frames(tester, 20);
        await shot('document');
        await tester.tap(_key('document:file.saveAs'));
        await frames(tester, 20);
        expect(share.paths, ['/tmp/share/Física 3 4.formea']);
        expect((await sent()).pages, hasLength(2));

        await shell.save(session);
        shell.activate(null);
        await frames(tester, 20);
        final id = services.library.documents.single.id;
        await tester.tap(_key('entry:menu:$id'));
        await frames(tester, 20);
        await shot('library');
        final pdf = tester.getRect(_key('entry:sendPdf:$id'));
        expect(
          pdf.bottom,
          lessThanOrEqualTo(tester.getRect(_key('entry:send:$id')).top),
        );
        expect(
          find.text(lookupAppL10n(Locale(language)).sendCopyDetail),
          findsOneWidget,
        );
        await tester.tap(_key('entry:send:$id'));
        await frames(tester, 20);
        expect(share.paths, hasLength(2));

        await shell.close(session);
        await shell.sendEntry(id);
        expect(share.paths.last, '/tmp/share/Física 3 4.formea');
        expect((await sent()).pages, hasLength(2));

        final before = await services.library.read(id);
        await shell.sendEntryPdf(id);
        expect(share.paths.last, '/tmp/share/Física 3 4.pdf');
        expect(await services.library.read(id), before);
        expect(shell.active, isNull);
        await frames(tester, 20);
      },
    );
  }

  testWidgets('a computer goes on choosing where to save', (tester) async {
    final shell = ShellController(await memoryServices());
    addTearDown(shell.dispose);
    expect(shell.sendsCopies, isFalse);
  });
}
