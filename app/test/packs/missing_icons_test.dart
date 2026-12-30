import 'package:board_app/app/app_services.dart';
import 'package:board_app/packs/library_manager.dart';
import 'package:board_app/packs/pack_compile.dart';
import 'package:board_app/packs/pack_import_view.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/shell/shell_controller.dart' show DrawioFlows;
import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart' show BoardLockBadge;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/drawio_files.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';
import 'pack_store_test.dart' show awsZip;

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  late FakeDialogs dialogs;
  late AppServices services;

  Future<DocumentSession> importAws(
    WidgetTester tester, {
    double width = 1400,
    String language = 'en',
    PlanStore? plan,
  }) async {
    dialogs = FakeDialogs()..drawio = drawioFile('aws.drawio');
    services = await memoryServices(dialogs: dialogs, plan: plan);
    await services.packs.load();
    final shell = await pumpApp(
      tester,
      services,
      width: width,
      language: language,
    );
    final done = shell.importDrawio();
    await frames(tester, 12);
    done.ignore();
    return shell.active!;
  }

  final add = _key('alert:Add AWS icons');

  ShapeNode icon(DocumentSession s, String shape) => s.document.allNodes
      .whereType<ShapeNode>()
      .firstWhere((n) => n.shape == shape);

  Future<void> addLibrary(WidgetTester tester) async {
    dialogs.zips = [PickedFile(name: 'Icon-package.zip', bytes: awsZip)];
    await tester.ensureVisible(_key('pack:choose'));
    await frames(tester, 2);
    await tester.tap(_key('pack:choose'));
    await frames(tester, 12);
  }

  testWidgets('the import offers the library, and Done is the diagram', (
    tester,
  ) async {
    final s = await importAws(tester);
    expect(find.text('Imported with differences'), findsOneWidget);
    final missing = find.text(
      'Icons shown as boxes until you add their library',
    );
    expect(missing, findsOneWidget);
    expect(
      find.descendant(
        of: find.ancestor(of: missing, matching: find.byType(Row)).first,
        matching: find.text('11'),
      ),
      findsOneWidget,
    );
    await tester.tap(add);
    await frames(tester, 12);
    expect(find.byType(PackImportView), findsOneWidget);
    expect(find.text('Add AWS'), findsOneWidget);

    final bucket = icon(s, 'aws.simpleStorageService');
    expect(s.controller.shapes.has(bucket.shape), isFalse);
    await addLibrary(tester);
    expect(find.text('Added 2 icons to the shapes panel.'), findsOneWidget);
    expect(s.controller.shapes.has(bucket.shape), isTrue);
    expect(
      identical(icon(s, 'aws.simpleStorageService'), bucket),
      isTrue,
      reason: 'the document does not change: the icon was there',
    );

    await tester.tap(_key('pack:done'));
    await frames(tester, 12);
    expect(find.byType(LibraryManagerDialog), findsNothing);
  });

  testWidgets('OK leaves the boxes; one offers the library when selected', (
    tester,
  ) async {
    final s = await importAws(tester);
    await tester.tap(_key('alert:OK'));
    await frames(tester, 12);
    expect(find.byType(LibraryManagerDialog), findsNothing);

    s.controller.select([icon(s, 'aws.lambda').id]);
    await frames(tester);
    await tester.tap(_key('bar:addIcons'));
    await frames(tester, 12);
    expect(find.text('Add AWS'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await frames(tester, 12);
    expect(find.byType(LibraryList), findsOneWidget);
    expect(find.byType(PackImportView), findsNothing);
  });

  bool locked(String button) => find
      .descendant(of: _key(button), matching: find.byType(BoardLockBadge))
      .evaluate()
      .isNotEmpty;

  testWidgets('on the free plan it is still the plan that adds it, and every '
      'button on the way says so', (tester) async {
    final s = await importAws(
      tester,
      plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
    );
    expect(locked('alert:Add AWS icons'), isTrue);
    expect(locked('alert:OK'), isFalse);
    await tester.tap(_key('alert:OK'));
    await frames(tester, 12);
    s.controller.select([icon(s, 'aws.lambda').id]);
    await frames(tester);
    expect(locked('bar:addIcons'), isTrue);
    await tester.tap(_key('bar:addIcons'));
    await frames(tester, 12);
    expect(find.byType(PlusSheet), findsNothing);
    expect(find.byType(PackImportView), findsOneWidget);
    expect(locked('pack:download'), isTrue);
    expect(locked('pack:choose'), isTrue);
    await addLibrary(tester);
    expect(find.byType(PlusSheet), findsOneWidget);
    expect(find.text('Importing libraries is part of Formea+'), findsOneWidget);
    Navigator.of(tester.element(find.byType(PlusSheet))).pop();
    await frames(tester, 12);
    expect(services.packs.isImported('aws'), isFalse);
  });

  testWidgets('who has Formea+ sees no lock', (tester) async {
    final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
    final s = await importAws(tester, plan: plan);
    expect(locked('alert:Add AWS icons'), isTrue);
    await tester.tap(_key('alert:OK'));
    await frames(tester, 12);
    s.controller.select([icon(s, 'aws.lambda').id]);
    await frames(tester);
    expect(locked('bar:addIcons'), isTrue);
    await plan.buy((await plan.offers()).first);
    await frames(tester);
    expect(locked('bar:addIcons'), isFalse);
    await tester.tap(_key('bar:addIcons'));
    await frames(tester, 12);
    expect(locked('pack:download'), isFalse);
    expect(locked('pack:choose'), isFalse);
  });

  testWidgets('with the library here nothing is missing', (tester) async {
    dialogs = FakeDialogs();
    services = await memoryServices(dialogs: dialogs);
    expect(await services.packs.addableName('aws'), 'AWS');
    expect(await services.packs.addableName('k8s'), isNull);
    expect(await services.packs.addableName('nobody'), isNull);
    await services.packs.import('aws', [
      PackSourceZip('Icon-package.zip', awsZip),
    ]);
    expect(await services.packs.addableName('aws'), isNull);
  });

  for (final width in testWidths) {
    for (final language in testLanguages) {
      testWidgets('fits at $width in $language', (tester) async {
        await importAws(
          tester,
          width: width,
          language: language,
          plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
        );
        expect(tester.takeException(), isNull);
        expect(overflowingFlexes(tester), isEmpty);
      });
    }
  }
}
