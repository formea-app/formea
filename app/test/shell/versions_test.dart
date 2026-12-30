import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/document_source.dart';
import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/handwriting.dart';

void main() {
  late ManualClock clock;

  Future<(ShellController, String)> twoVersions(
    WidgetTester tester, {
    double width = 1400,
    String language = 'en',
  }) async {
    clock = ManualClock(DateTime(2026, 3, 4, 9));
    final shell = await pumpApp(
      tester,
      await memoryServices(clock: clock),
      width: width,
      language: language,
    );
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester);
    s.controller.run('insert.sticky');
    s.controller.commitTextEdit();
    s.rename('One');
    await s.save();
    clock.advance(const Duration(hours: 1));
    s.controller.apply([
      for (final n in s.document.allNodes.whereType<ShapeNode>().toList())
        DeleteOp(n.id),
    ], label: 'test');
    s.rename('Two');
    await s.save();
    await frames(tester);
    return (shell, (s.source as LibrarySource).id);
  }

  int shapes(ShellController shell) =>
      shell.active!.document.allNodes.whereType<ShapeNode>().length;

  for (final language in testLanguages) {
    for (final width in testWidths) {
      testWidgets('going back is one step to undo, and keeps the present '
          '($language, $width)', (tester) async {
        final (shell, id) = await twoVersions(
          tester,
          width: width,
          language: language,
        );
        final library = shell.services.library;
        expect(shapes(shell), 0);
        shell.active!.controller.run(ShellCommand.versions);
        await frames(tester, 12);
        final v = (await library.versionsOf(id)).single;
        final row = find.byKey(
          ValueKey('version:${v.at.millisecondsSinceEpoch}'),
        );
        expect(row, findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(row);
        await frames(tester, 12);
        final restore = lookupAppL10n(Locale(language)).versionRestore;
        await tester.tap(find.text(restore));
        await frames(tester, 20);

        expect(row, findsNothing, reason: 'the sheet closed');
        expect(shapes(shell), 1);
        expect(shell.active!.title, 'Two', reason: 'it keeps its name');
        expect(await library.versionsOf(id), hasLength(2));
        shell.active!.controller.undo();
        expect(shapes(shell), 0);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the picture of a version shows what was written in it', (
    tester,
  ) async {
    final clock = ManualClock(DateTime(2026, 3, 4, 9));
    final renderer = FlutterDocumentRenderer();
    final shell = await pumpApp(
      tester,
      await memoryServices(
        clock: clock,
        preview: (c) => tester.runAsync<Uint8List?>(
          () => renderer.preview(c, MemoryAssetImages()),
        ),
      ),
      width: 1400,
      language: 'en',
    );
    final s = shell.newDocument(profile: BoardProfile.notebook);
    await frames(tester);
    final c = s.controller;
    addInk(
      c,
      Handwriting().line('Limits', x: 90, baseline: 200, unit: 3).strokes,
      size: 6,
    );
    await s.save();
    clock.advance(const Duration(hours: 1));
    c.apply([
      for (final n in s.document.allNodes.whereType<InkNode>().toList())
        DeleteOp(n.id),
    ], label: 'test');
    await s.save();
    await frames(tester);

    Future<int> ink(Uint8List png) async => (await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(png);
      final image = (await codec.getNextFrame()).image;
      final data = (await image.toByteData())!;
      image.dispose();
      var dark = 0;
      for (var i = 0; i < data.lengthInBytes; i += 4) {
        if (data.getUint8(i) < 90 && data.getUint8(i + 1) < 90) dark++;
      }
      return dark;
    }))!;
    final library = shell.services.library;
    final id = (s.source as LibrarySource).id;
    final v = (await library.versionsOf(id)).single;
    expect(await ink((await library.versionPreview(id, v.at))!), isPositive);
    expect(await ink((await library.preview(id))!), 0);
  });

  testWidgets('a version opens as another document', (tester) async {
    final (shell, id) = await twoVersions(tester);
    final session = shell.active!;
    final v = (await shell.services.library.versionsOf(id)).single;
    final copy = (await shell.openVersionAsCopy(session, v))!;
    await copy.save();
    expect(copy.title, 'One copy');
    expect(copy.document.allNodes.whereType<ShapeNode>(), hasLength(1));
    expect(session.document.allNodes.whereType<ShapeNode>(), isEmpty);
    expect(shell.services.library.documents, hasLength(2));
    await frames(tester);
  });

  testWidgets('a version that is gone says so and changes nothing', (
    tester,
  ) async {
    final (shell, id) = await twoVersions(tester);
    final library = shell.services.library;
    final v = (await library.versionsOf(id)).single;
    await library.fs.delete(
      '${library.root}/versions/$id.${v.at.millisecondsSinceEpoch}.formea',
    );
    final notices = <ShellNotice>[];
    shell.notices.listen(notices.add);
    final revision = shell.active!.document.revision;
    expect(await shell.restoreVersion(shell.active!, v), isFalse);
    expect(shell.active!.document.revision, revision);
    await frames(tester);
    expect(notices.single, isA<VersionFailedNotice>());
  });
}
