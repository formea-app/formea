import 'package:board_app/app/app_services.dart';
import 'package:board_app/home/backup_nudge.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_app/sync/sync_links.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

const _card = 'home:backupNudge';

Future<List<String>> _documents(AppServices services, int count) async {
  final ids = <String>[];
  for (var i = 0; i < count; i++) {
    final doc = Document.blank(
      profile: BoardProfile.board,
      pageName: 'Page',
      layerName: 'Layer',
    );
    final id = services.library.newId();
    await services.library.save(
      id,
      BoardCodec.encode(doc, modifiedAt: DateTime(2026)),
      title: 'Document ${services.library.documents.length + 1}',
      profile: BoardProfile.board,
      preview: tinyPng,
    );
    ids.add(id);
  }
  return ids;
}

Future<AppServices> _services({
  int documents = 3,
  bool sells = true,
  bool cloud = true,
  bool welcome = false,
  Set<String> owned = const {},
  MemoryStorageFs? fs,
  FakeDialogs? dialogs,
}) async {
  final plan = PlanStore.memory(
    bridge: sells ? PreviewPurchaseBridge() : const NoStoreBridge(),
    owned: owned,
  );
  final services = await memoryServices(
    fs: fs,
    plan: plan,
    welcome: welcome,
    dialogs: dialogs,
  );
  plan.includesCloud = cloud;
  await _documents(services, documents);
  return services;
}

Future<void> _pump(
  WidgetTester tester,
  AppServices services, {
  Size size = const Size(390, 844),
  String language = 'en',
}) async {
  await pumpApp(tester, services, width: size.width, language: language);
  setWindow(tester, size);
  await frames(tester, 8);
}

List<String> _benefits(WidgetTester tester) {
  final rows = <(double, String)>[];
  for (final e in find.byWidgetPredicate((w) {
    final k = w.key;
    return k is ValueKey<String> && k.value.startsWith('plus:benefit:');
  }, skipOffstage: false).evaluate()) {
    final key = (e.widget.key! as ValueKey<String>).value;
    final box = e.renderObject! as RenderBox;
    rows.add((box.localToGlobal(Offset.zero).dy, key.split(':').last));
  }
  rows.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final r in rows) r.$2];
}

void main() {
  final phone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets(
    'with three documents the card states that number, above the '
    'documents',
    variant: phone,
    (tester) async {
      final services = await _services();
      await _pump(tester, services);
      expect(_key(_card), findsOneWidget);
      expect(
        find.text('Your 3 documents live only on this device'),
        findsOneWidget,
      );
      expect(
        find.text('Keep a free copy of them all in one file, with no account.'),
        findsOneWidget,
      );
      expect(find.text('Back up everything…'), findsOneWidget);
      expect(find.text('Cloud copy with Formea+'), findsOneWidget);
      final (free, paid) = (
        tester.getRect(_key('$_card:save')),
        tester.getRect(_key('$_card:cloud')),
      );
      expect(
        paid.top > free.top || paid.left >= free.right,
        isTrue,
        reason: '$free $paid',
      );
      expect(
        tester.getBottomLeft(_key(_card)).dy,
        lessThanOrEqualTo(tester.getTopLeft(_key('home:search')).dy),
      );
      expect(find.byType(PlusSheet), findsNothing);
    },
  );

  testWidgets(
    'the number is the real one and follows the library',
    variant: phone,
    (tester) async {
      final services = await _services(documents: 5);
      await _pump(tester, services);
      expect(
        find.text('Your 5 documents live only on this device'),
        findsOneWidget,
      );
      await tester.runAsync(() => _documents(services, 1));
      await frames(tester, 4);
      expect(
        find.text('Your 6 documents live only on this device'),
        findsOneWidget,
      );
      final ids = [for (final e in services.library.documents) e.id];
      await tester.runAsync(() => services.library.moveToTrash(ids.first));
      await frames(tester, 4);
      expect(
        find.text('Your 5 documents live only on this device'),
        findsOneWidget,
      );
    },
  );

  testWidgets('with two documents there is no card', variant: phone, (
    tester,
  ) async {
    final services = await _services(documents: 2);
    await _pump(tester, services);
    expect(_key('home:search'), findsOneWidget);
    expect(_key(_card), findsNothing);
    await tester.runAsync(() => _documents(services, 1));
    await frames(tester, 4);
    expect(_key(_card), findsOneWidget);
  });

  testWidgets('a build that does not sell never shows it', variant: phone, (
    tester,
  ) async {
    final services = await _services(documents: 6, sells: false);
    await _pump(tester, services);
    expect(_key('home:search'), findsOneWidget);
    expect(_key(_card), findsNothing);
  });

  testWidgets(
    'a build without the cloud copy never shows it: the plan could not '
    'keep the promise',
    variant: phone,
    (tester) async {
      final services = await _services(documents: 6, cloud: false);
      await _pump(tester, services);
      expect(_key(_card), findsNothing);
    },
  );

  testWidgets('whoever has the plan never sees it', variant: phone, (
    tester,
  ) async {
    final services = await _services(owned: {PlanProducts.yearly});
    expect(services.plan.isPlus, isTrue);
    await _pump(tester, services);
    expect(_key(_card), findsNothing);
  });

  testWidgets(
    'documents that already have a cloud copy are not counted',
    variant: phone,
    (tester) async {
      final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
      final services = await memoryServices(
        plan: plan,
        cloud: FakeCloud().account(),
        cloudCopy: true,
      );
      expect(plan.includesCloud, isTrue);
      final ids = await _documents(services, 4);
      for (final id in ids.take(2)) {
        await services.sync!.links.setLink(
          id,
          CloudLink(board: 'b-$id', role: CloudRole.editor),
        );
      }
      expect(deviceOnlyCount(services.library.documents, services.sync), 2);
      expect(backupNudgeCount(services), isNull);
      await _pump(tester, services);
      expect(_key(_card), findsNothing);

      await tester.runAsync(() => _documents(services, 1));
      await frames(tester, 4);
      expect(
        find.text('Your 3 documents live only on this device'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'its main button makes the free backup, and the card is done',
    variant: phone,
    (tester) async {
      final dialogs = FakeDialogs()..declineSave = true;
      final services = await _services(dialogs: dialogs);
      await _pump(tester, services);
      await tester.tap(_key('$_card:save'));
      await frames(tester, 12);
      expect(_key(_card), findsOneWidget);
      expect(services.settings.value.backupNudgeDismissed, isFalse);

      dialogs.declineSave = false;
      await tester.tap(_key('$_card:save'));
      await frames(tester, 20);
      expect(find.byType(PlusSheet), findsNothing);
      expect(dialogs.exports.single.$3, FileKind.zip);
      expect(find.text('Backup saved'), findsOneWidget);
      expect(find.text('Documents in the backup: 3'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await frames(tester, 12);
      expect(_key(_card), findsNothing);
      expect(services.settings.value.backupNudgeDismissed, isTrue);
    },
  );

  testWidgets(
    'the other opens the payment sheet about the cloud copy, its '
    'benefit first; closing the sheet keeps the card',
    variant: phone,
    (tester) async {
      final services = await _services();
      await _pump(tester, services);
      await tester.tap(_key('$_card:cloud'));
      await frames(tester, 12);
      expect(find.byType(PlusSheet), findsOneWidget);
      expect(find.text('Cloud backup is part of Formea+'), findsOneWidget);
      expect(_benefits(tester).first, 'cloud');

      Navigator.of(tester.element(find.byType(PlusSheet))).pop();
      await frames(tester, 12);
      expect(find.byType(PlusSheet), findsNothing);
      expect(_key(_card), findsOneWidget);
      expect(services.settings.value.backupNudgeDismissed, isFalse);
    },
  );

  testWidgets('buying the plan takes the card away by itself', variant: phone, (
    tester,
  ) async {
    final services = await _services();
    await _pump(tester, services);
    expect(_key(_card), findsOneWidget);
    final offers = await tester.runAsync(services.plan.offers);
    await tester.runAsync(() => services.plan.buy(offers!.first));
    await frames(tester, 6);
    expect(services.plan.isPlus, isTrue);
    expect(_key(_card), findsNothing);
    expect(services.settings.value.backupNudgeDismissed, isFalse);
  });

  testWidgets(
    'the X closes it for good: not after more documents, not after a '
    'relaunch',
    variant: phone,
    (tester) async {
      final fs = MemoryStorageFs();
      final services = await _services(fs: fs);
      await _pump(tester, services);
      await tester.tap(_key('$_card:dismiss'));
      await frames(tester, 6);
      expect(_key(_card), findsNothing);
      expect(find.byType(PlusSheet), findsNothing);
      expect(services.settings.value.backupNudgeDismissed, isTrue);

      await tester.runAsync(() => _documents(services, 2));
      await frames(tester, 4);
      expect(_key(_card), findsNothing);

      await tester.pumpWidget(const SizedBox());
      final again = await memoryServices(
        fs: fs,
        plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
      );
      again.plan.includesCloud = true;
      expect(again.library.documents, hasLength(5));
      expect(again.settings.value.backupNudgeDismissed, isTrue);
      await _pump(tester, again);
      expect(_key('home:search'), findsOneWidget);
      expect(_key(_card), findsNothing);
    },
  );

  testWidgets(
    'the launch that showed the welcome shows no card; the next one does',
    variant: phone,
    (tester) async {
      final fs = MemoryStorageFs();
      final services = await _services(fs: fs, welcome: true);
      await _pump(tester, services);
      expect(services.welcome.shownThisRun, isTrue);
      await tester.tap(_key('welcome:skip'));
      await frames(tester, 12);
      expect(_key('home:search'), findsOneWidget);
      expect(_key(_card), findsNothing);

      await tester.pumpWidget(const SizedBox());
      final again = await memoryServices(
        fs: fs,
        plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
        welcome: true,
      );
      again.plan.includesCloud = true;
      await _pump(tester, again);
      expect(again.welcome.shownThisRun, isFalse);
      expect(_key(_card), findsOneWidget);
    },
  );

  testWidgets('searching hides it: only the results show', variant: phone, (
    tester,
  ) async {
    final services = await _services();
    await _pump(tester, services);
    await tester.enterText(
      find.descendant(
        of: _key('home:search'),
        matching: find.byType(EditableText),
      ),
      'Document',
    );
    await frames(tester, 6);
    expect(_key(_card), findsNothing);
  });

  testWidgets('the switch turns it off', variant: phone, (tester) async {
    final services = await _services(documents: 4);
    expect(backupNudgeCount(services), 4);
    expect(backupNudgeCount(services, enabled: false), isNull);
  });

  for (final language in testLanguages) {
    testWidgets(
      'fits a 320 wide phone without overflow ($language)',
      variant: phone,
      (tester) async {
        final services = await _services(documents: 12);
        await _pump(
          tester,
          services,
          size: const Size(320, 568),
          language: language,
        );
        expect(_key(_card), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(overflowingFlexes(tester), isEmpty);
        final card = tester.getRect(_key(_card));
        expect(card.left, greaterThanOrEqualTo(0));
        expect(card.right, lessThanOrEqualTo(320));
        for (final k in ['$_card:save', '$_card:cloud', '$_card:dismiss']) {
          final r = tester.getRect(_key(k));
          expect(r.left, greaterThanOrEqualTo(card.left));
          expect(r.right, lessThanOrEqualTo(card.right));
          expect(r.height, greaterThanOrEqualTo(44));
        }
        if (language == 'es') {
          expect(
            find.text('Tus 12 documentos viven solo en este dispositivo'),
            findsOneWidget,
          );
          expect(
            find.text(
              'Guarda gratis una copia de todos en un solo archivo, sin '
              'cuenta.',
            ),
            findsOneWidget,
          );
          expect(find.text('Guardar todo en una copia…'), findsOneWidget);
        }
      },
    );
  }

  testWidgets(
    'under a mouse it shows the same card',
    (tester) async {
      final services = await _services();
      await pumpApp(tester, services, width: 1280);
      await frames(tester, 8);
      expect(_key(_card), findsOneWidget);
      expect(overflowingFlexes(tester), isEmpty);
      await tester.tap(_key('$_card:dismiss'));
      await frames(tester, 6);
      expect(_key(_card), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
