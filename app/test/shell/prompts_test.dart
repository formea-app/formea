import 'package:board_app/platform/file_dialogs.dart' show FileKind;
import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/licenses_sheet.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_core/board_core.dart' show BoardProfile;
import 'package:board_io/board_io.dart' show documentInPicture;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../home/home_page_test.dart' show addDocument;
import '../support/app_harness.dart';
import '../support/fakes.dart';

ValueKey<String> _k(String key) => ValueKey(key);

Future<void> _settle(WidgetTester tester) => frames(tester, 12);

Future<void> _reveal(WidgetTester tester, String key) async {
  await Scrollable.ensureVisible(
    tester.element(find.byKey(_k(key))),
    alignment: 0.5,
  );
  await frames(tester, 2);
}

Future<String> _trashOne(LibraryStore library) async {
  await addDocument(library, 'Old notes');
  final id = library.documents.single.id;
  await library.moveToTrash(id);
  return id;
}

Future<void> _askDelete(
  WidgetTester tester,
  String id, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  await tester.tap(find.byKey(_k('entry:$id')), kind: kind);
  await _settle(tester);
  await tester.tap(find.byKey(_k('entry:delete:$id')), kind: kind);
  await _settle(tester);
}

void main() {
  testWidgets('the document-actions menu exports, renames, saves, closes', (
    tester,
  ) async {
    final dialogs = FakeDialogs();
    final services = await memoryServices(dialogs: dialogs);
    final shell = await pumpApp(tester, services, width: 390);
    final session = shell.newDocument(profile: BoardProfile.diagram);
    session.controller.insertShape('basic.rect');
    await _settle(tester);

    Future<void> choose(List<String> path) async {
      await tester.tap(find.byKey(_k('workspace:actions')));
      await _settle(tester);
      for (final key in path) {
        await tester.tap(find.byKey(_k(key)));
        await _settle(tester);
      }
    }

    await choose(['workspace:export', 'export:${ShellCommand.exportPng}']);
    expect(dialogs.exports.single.$3, FileKind.png);
    expect(find.byKey(_k('notice')), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await _settle(tester);
    expect(find.byKey(_k('notice')), findsNothing);

    final settings = services.settings;
    expect(settings.value.editablePictures, isFalse);
    expect(documentInPicture(dialogs.exports.single.$2), isNull);
    await tester.tap(find.byKey(_k('workspace:actions')));
    await _settle(tester);
    await tester.tap(find.byKey(_k('workspace:export')));
    await _settle(tester);
    expect(find.textContaining('even what is covered'), findsOneWidget);
    await tester.tap(find.byKey(_k('export:editable')));
    await _settle(tester);
    expect(settings.value.editablePictures, isTrue);
    await choose(['workspace:export', 'export:${ShellCommand.exportPng}']);
    expect(documentInPicture(dialogs.exports.last.$2), isNotNull);
    await tester.pump(const Duration(seconds: 6));
    await _settle(tester);

    await choose(['document:rename']);
    await tester.enterText(find.byKey(_k('rename:field')), 'Plan');
    await tester.tap(find.byKey(_k('rename:ok')));
    await _settle(tester);
    expect(session.title, 'Plan');

    await choose(['document:${ShellCommand.save}']);
    expect(session.isDirty, isFalse);

    await choose(['document:${ShellCommand.close}']);
    expect(shell.sessions, isEmpty);
    expect(shell.active, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('under a finger, deleting for good is an action group', (
    tester,
  ) async {
    final services = await memoryServices();
    final library = services.library;
    final id = await _trashOne(library);
    await pumpApp(tester, services, width: 390);
    await _reveal(tester, 'home:trash');
    await tester.tap(find.byKey(_k('home:trash')));
    await _settle(tester);
    expect(find.byKey(_k('home:trashScreen')), findsOneWidget);

    await _askDelete(tester, id);
    expect(find.byKey(_k('actions:Delete')), findsOneWidget);
    expect(find.byKey(_k('alert:Delete')), findsNothing);
    await tester.tap(find.byKey(_k('actions:cancel')));
    await _settle(tester);
    expect(library.trash, hasLength(1));

    await _askDelete(tester, id);
    await tester.tap(find.byKey(_k('actions:Delete')));
    await _settle(tester);
    expect(library.trash, isEmpty);
  });

  testWidgets(
    'with a mouse, deleting for good is an alert',
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
    (tester) async {
      final services = await memoryServices();
      final library = services.library;
      final id = await _trashOne(library);
      const mouse = PointerDeviceKind.mouse;
      await pumpApp(tester, services, width: 1280);
      await _reveal(tester, 'home:trash');
      await tester.tap(find.byKey(_k('home:trash')), kind: mouse);
      await _settle(tester);

      await _askDelete(tester, id, kind: mouse);
      expect(find.byKey(_k('alert:Delete')), findsOneWidget);
      expect(find.byKey(_k('actions:Delete')), findsNothing);
      await tester.tap(find.byKey(_k('alert:Cancel')), kind: mouse);
      await _settle(tester);
      expect(library.trash, hasLength(1));

      await _askDelete(tester, id, kind: mouse);
      await tester.tap(find.byKey(_k('alert:Delete')), kind: mouse);
      await _settle(tester);
      expect(library.trash, isEmpty);
    },
  );

  testWidgets('a notice shows over the window and goes away by itself', (
    tester,
  ) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 390);
    shell.notify(const ExportedNotice(FileKind.pdf));
    await _settle(tester);
    expect(find.byKey(_k('notice')), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await _settle(tester);
    expect(find.byKey(_k('notice')), findsNothing);
  });

  testWidgets('the about box leads to the licences', (tester) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 390);
    shell.run(ShellCommand.about);
    await _settle(tester);
    expect(find.byKey(_k('alert:OK')), findsOneWidget);
    await tester.tap(find.byKey(_k('alert:Licences')));
    await _settle(tester);
    expect(find.byType(LicensesSheet), findsOneWidget);
    expect(find.byKey(_k('alert:OK')), findsNothing);
  });

  testWidgets('a document slides in over the home and out again', (
    tester,
  ) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 390);
    final home = find.byKey(_k('shell:home'));
    final page = find.byKey(_k('workspace:title'));
    await tester.tap(find.byKey(_k('home:new:diagram')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(home, findsOneWidget);
    expect(page, findsOneWidget);
    final x = tester.getTopLeft(page).dx;
    await _settle(tester);
    expect(home, findsNothing);
    expect(tester.getTopLeft(page).dx, lessThan(x));

    await tester.tap(find.byKey(_k('workspace:back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(home, findsOneWidget);
    expect(shell.active, isNull);
    await _settle(tester);
    expect(home, findsOneWidget);
    expect(page, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
