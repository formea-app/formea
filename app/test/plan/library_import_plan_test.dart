import 'dart:async';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/packs/library_manager.dart';
import 'package:board_app/packs/pack_compile.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/shell/workspace_page.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../packs/pack_store_test.dart' show awsZip;
import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/plus_welcome.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  late FakeDialogs dialogs;
  late PlanStore plan;
  late AppServices services;

  setUp(() async {
    dialogs = FakeDialogs();
    plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
    services = await memoryServices(dialogs: dialogs, plan: plan);
  });

  Future<DocumentSession> openManager(WidgetTester tester) async {
    await services.packs.load();
    final shell = await pumpApp(tester, services);
    final session = shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester);
    unawaited(
      showLibraryManager(tester.element(find.byType(WorkspacePage)), services),
    );
    await frames(tester);
    return session;
  }

  Future<void> tapInList(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      120,
      scrollable: find
          .descendant(
            of: find.byType(LibraryManagerDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(finder);
    await frames(tester, 2);
    await tester.tap(finder);
    await frames(tester);
  }

  List<String> librariesOf(DocumentSession s) => [
    for (final lib in s.controller.shapes.libraries) lib.id,
  ];

  testWidgets('a new library stops at the offer; buying carries on', (
    tester,
  ) async {
    final session = await openManager(tester);
    await tapInList(tester, _key('libraries:add:aws'));
    dialogs.zips = [PickedFile(name: 'Icon-package.zip', bytes: awsZip)];

    await tester.tap(_key('pack:choose'));
    await frames(tester, 12);
    expect(find.text('Importing libraries is part of Formea+'), findsOneWidget);
    Navigator.of(tester.element(find.byType(PlusSheet))).pop();
    await frames(tester, 12);
    expect(services.packs.isImported('aws'), isFalse);
    expect(librariesOf(session), isNot(contains('aws')));

    await tester.tap(_key('pack:choose'));
    await frames(tester, 12);
    await tester.ensureVisible(_key('plus:buy'));
    await tester.tap(_key('plus:buy'));
    await startAfterWelcome(tester);
    expect(plan.isPlus, isTrue);
    expect(find.byType(PlusSheet), findsNothing);
    await frames(tester, 12);
    expect(find.text('Added 2 icons to the shapes panel.'), findsOneWidget);
    expect(services.packs.isImported('aws'), isTrue);
    expect(librariesOf(session), contains('aws'));
  });

  testWidgets('a library imported before keeps working on the free plan', (
    tester,
  ) async {
    final imported = await services.packs.import('aws', [
      PackSourceZip('Icon-package.zip', awsZip),
    ]);
    expect(imported.ok, isTrue);
    expect(plan.isPlus, isFalse);

    final session = await openManager(tester);
    expect(librariesOf(session), contains('aws'));

    await tapInList(tester, _key('libraries:update:aws'));
    dialogs.zips = [PickedFile(name: 'Icon-package.zip', bytes: awsZip)];
    await tester.tap(_key('pack:choose'));
    await frames(tester, 12);
    expect(find.byType(PlusSheet), findsNothing);
    expect(find.text('Added 2 icons to the shapes panel.'), findsOneWidget);
    expect(librariesOf(session), contains('aws'));
  });
}
