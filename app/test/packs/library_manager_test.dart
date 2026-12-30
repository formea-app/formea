import 'dart:async';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/packs/library_manager.dart';
import 'package:board_app/packs/pack_import_view.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/shell/workspace_page.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';
import 'pack_store_test.dart' show awsZip, strangerZip;

void main() {
  late FakeDialogs dialogs;
  late FakeUrlOpener links;
  late AppServices services;

  Future<DocumentSession> openManager(
    WidgetTester tester, {
    double width = 1400,
    String language = 'en',
  }) async {
    dialogs = FakeDialogs();
    links = FakeUrlOpener();
    services = await memoryServices(dialogs: dialogs, links: links);
    await services.packs.load();
    final shell = await pumpApp(
      tester,
      services,
      width: width,
      language: language,
    );
    final session = shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester);
    final more = find.byKey(const ValueKey('library:more'));
    final toggle = find.byKey(const ValueKey('topbar:library'));
    if (more.evaluate().isEmpty && toggle.evaluate().isNotEmpty) {
      await tester.tap(toggle);
      await frames(tester);
    }
    if (more.evaluate().isNotEmpty) {
      await tester.tap(more);
    } else {
      unawaited(
        showLibraryManager(
          tester.element(find.byType(WorkspacePage)),
          services,
        ),
      );
    }
    await frames(tester);
    return session;
  }

  Finder inManager(Finder finder) =>
      find.descendant(of: find.byType(LibraryManagerDialog), matching: finder);

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      120,
      scrollable: inManager(find.byType(Scrollable)).first,
    );
    await tester.ensureVisible(finder);
    await frames(tester, 2);
  }

  List<String> librariesOf(DocumentSession s) => [
    for (final lib in s.controller.shapes.libraries) lib.id,
  ];

  testWidgets('lists the libraries by group with their notices', (
    tester,
  ) async {
    await openManager(tester);
    expect(inManager(find.text('Shape libraries')), findsOneWidget);
    for (final group in ['General', 'Software', 'Network', 'Cloud']) {
      await reveal(tester, inManager(find.text(group)));
    }
    final k8s = services.packs.pack('k8s')!;
    await reveal(tester, find.byKey(const ValueKey('libraries:row:k8s')));
    expect(inManager(find.text(k8s.notice!)), findsOneWidget);
    expect(find.byKey(const ValueKey('libraries:remove:k8s')), findsNothing);
    final aws = (await services.packs.recipe('aws'))!.recipe;
    await reveal(tester, find.byKey(const ValueKey('libraries:add:aws')));
    expect(inManager(find.text(aws.notice!)), findsOneWidget);
    await reveal(tester, find.byKey(const ValueKey('libraries:add:gcp')));
    expect(find.textContaining('Azure'), findsNothing);
  });

  testWidgets('adds a set from the download, then removes it', (tester) async {
    final session = await openManager(tester);
    await reveal(tester, find.byKey(const ValueKey('libraries:add:aws')));
    await tester.tap(find.byKey(const ValueKey('libraries:add:aws')));
    await frames(tester);
    expect(find.text('Add AWS'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pack:openPage')));
    await frames(tester);
    final recipe = (await services.packs.recipe('aws'))!.recipe;
    expect(links.opened, [Uri.parse(recipe.sourceUrl!)]);
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.tap(find.byKey(const ValueKey('pack:copy')));
    await frames(tester);
    expect(copied, recipe.sourceUrl);
    expect(find.byTooltip('Address copied'), findsOneWidget);

    final choose = find.byKey(const ValueKey('pack:choose'));
    await tester.scrollUntilVisible(
      choose,
      120,
      scrollable: find
          .descendant(
            of: find.byType(PackImportView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await frames(tester, 2);
    dialogs.zips = [PickedFile(name: 'other.zip', bytes: strangerZip)];
    await tester.tap(choose);
    await frames(tester);
    expect(find.byKey(const ValueKey('pack:problem')), findsOneWidget);
    expect(
      find.text(
        'These files are not the AWS icon download. Choose the zip from the '
        "owner's page.",
      ),
      findsOneWidget,
    );
    expect(librariesOf(session), isNot(contains('aws')));

    dialogs.zips = [PickedFile(name: 'Icon-package.zip', bytes: awsZip)];
    await tester.ensureVisible(choose);
    await frames(tester, 2);
    await tester.tap(choose);
    await frames(tester);
    expect(find.text('Added 2 icons to the shapes panel.'), findsOneWidget);
    expect(librariesOf(session), contains('aws'));
    expect(services.packs.isImported('aws'), isTrue);

    await tester.tap(find.byKey(const ValueKey('pack:done')));
    await frames(tester);
    expect(find.byKey(const ValueKey('libraries:add:aws')), findsNothing);
    await reveal(tester, find.byKey(const ValueKey('libraries:update:aws')));
    expect(
      inManager(find.textContaining('Release 2026-07-31')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('libraries:remove:aws')));
    await frames(tester);
    expect(find.text('Remove AWS?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('actions:Remove')));
    await frames(tester);
    expect(services.packs.isImported('aws'), isFalse);
    expect(librariesOf(session), isNot(contains('aws')));
    await reveal(tester, find.byKey(const ValueKey('libraries:add:aws')));

    await tester.tap(find.byKey(const ValueKey('libraries:close')));
    await frames(tester);
    expect(find.byType(LibraryManagerDialog), findsNothing);
  });

  for (final width in testWidths) {
    for (final language in testLanguages) {
      testWidgets('lays out without overflow: ${width.toInt()} px, $language', (
        tester,
      ) async {
        await openManager(tester, width: width, language: language);
        expect(tester.takeException(), isNull);
        expect(overflowingFlexes(tester), isEmpty);
        final add = find.byKey(const ValueKey('libraries:add:gcp'));
        await reveal(tester, add);
        expect(overflowingFlexes(tester), isEmpty);
        await tester.tap(add);
        await frames(tester);
        expect(tester.takeException(), isNull);
        expect(overflowingFlexes(tester), isEmpty);
      });
    }
  }
}
