import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/packs/library_manager.dart';
import 'package:board_app/packs/pack_import_view.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/shell/workspace_page.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../plan/plan_store_test.dart' show ScriptedBridge;
import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';
import 'pack_download_test.dart' show RecordingClient, zipAnswer;
import 'pack_store_test.dart' show awsZip;

void main() {
  late AppServices services;
  late RecordingClient client;
  late FakeUrlOpener links;

  Future<DocumentSession> openAws(
    WidgetTester tester,
    FutureOr<http.StreamedResponse> Function(http.BaseRequest) respond, {
    double width = 1400,
    String language = 'en',
    PlanStore? plan,
  }) async {
    client = RecordingClient(respond);
    links = FakeUrlOpener();
    services = await memoryServices(
      packDownloads: client.call,
      plan: plan,
      links: links,
    );
    await services.packs.load();
    final shell = await pumpApp(
      tester,
      services,
      width: width,
      language: language,
    );
    final session = shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester);
    unawaited(
      showLibraryManager(tester.element(find.byType(WorkspacePage)), services),
    );
    await frames(tester);
    final add = find.byKey(const ValueKey('libraries:add:aws'));
    await tester.scrollUntilVisible(
      add,
      120,
      scrollable: find
          .descendant(
            of: find.byType(LibraryManagerDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await frames(tester, 2);
    await tester.tap(add);
    await frames(tester);
    return session;
  }

  Finder key(String k) => find.byKey(ValueKey(k));

  Future<void> reveal(WidgetTester tester, String k) async {
    await tester.scrollUntilVisible(
      key(k),
      80,
      scrollable: find
          .descendant(
            of: find.byType(PackImportView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await frames(tester, 2);
  }

  Future<void> tapKey(WidgetTester tester, String k) async {
    await reveal(tester, k);
    await tester.ensureVisible(key(k));
    await frames(tester, 2);
    await tester.tap(key(k));
    await frames(tester);
  }

  List<String> librariesOf(DocumentSession s) => [
    for (final lib in s.controller.shapes.libraries) lib.id,
  ];

  testWidgets('shows the owner\'s words and page, then downloads and adds', (
    tester,
  ) async {
    final session = await openAws(tester, (_) => zipAnswer(awsZip));
    final recipe = (await services.packs.recipe('aws'))!.recipe;
    expect(find.text('Add AWS'), findsOneWidget);
    expect(find.text('What AWS says about these icons'), findsOneWidget);
    expect(find.text('“${recipe.usage}”'), findsOneWidget);
    expect(find.text('Open the AWS page'), findsOneWidget);
    expect(find.text('Download and add'), findsOneWidget);
    expect(find.text('I already have the zip'), findsOneWidget);
    expect(client.requests, isEmpty, reason: 'nothing before the tap');
    await tapKey(tester, 'pack:openPage');
    expect(links.opened, [Uri.parse(recipe.sourceUrl!)]);
    expect(client.requests, isEmpty, reason: 'the page is the browser\'s');

    await tapKey(tester, 'pack:download');
    await frames(tester, 10);
    expect([
      for (final r in client.requests) r.url.toString(),
    ], recipe.directDownloads);
    expect(find.text('Added 2 icons to the shapes panel.'), findsOneWidget);
    expect(librariesOf(session), contains('aws'));
    expect(services.packs.isImported('aws'), isTrue);
    expect(key('pack:done'), findsOneWidget);
  });

  testWidgets('Cancel stops the download and adds nothing', (tester) async {
    final body = StreamController<List<int>>();
    addTearDown(body.close);
    final session = await openAws(
      tester,
      (_) =>
          http.StreamedResponse(body.stream, 200, contentLength: awsZip.length),
    );
    await tapKey(tester, 'pack:download');
    body.add(awsZip.sublist(0, awsZip.length ~/ 2));
    await frames(tester);
    expect(key('pack:progress'), findsOneWidget);
    expect(find.textContaining('Downloading…'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PackImportView),
        matching: find.byWidgetPredicate((w) => w is PopScope && !w.canPop),
      ),
      findsOneWidget,
    );

    await tapKey(tester, 'pack:cancel');
    expect(key('pack:progress'), findsNothing);
    expect(find.text('Download stopped. Nothing was added.'), findsOneWidget);
    expect(librariesOf(session), isNot(contains('aws')));
    expect(services.packs.isImported('aws'), isFalse);
  });

  testWidgets('a page instead of the zip says the owner moved it', (
    tester,
  ) async {
    final session = await openAws(
      tester,
      (_) => http.StreamedResponse(
        Stream.value(
          Uint8List.fromList(utf8.encode('<!doctype html><p>Moved</p>')),
        ),
        200,
      ),
    );
    await tapKey(tester, 'pack:download');
    expect(key('pack:problem'), findsOneWidget);
    expect(
      find.text(
        'What came from AWS is not their icon download; they may have moved '
        'it. Open their page, download the zip and use “I already have the '
        'zip”.',
      ),
      findsOneWidget,
    );
    expect(librariesOf(session), isNot(contains('aws')));
  });

  testWidgets('a dropped connection says so, and trying again works', (
    tester,
  ) async {
    var fail = true;
    final session = await openAws(tester, (_) {
      if (fail) throw http.ClientException('no route to host');
      return zipAnswer(awsZip);
    });
    await tapKey(tester, 'pack:download');
    expect(
      find.text(
        'Could not download from AWS, or the download was cut short. Check '
        'the connection and try again.',
      ),
      findsOneWidget,
    );
    expect(librariesOf(session), isNot(contains('aws')));
    fail = false;
    await tapKey(tester, 'pack:download');
    await frames(tester, 10);
    expect(find.text('Added 2 icons to the shapes panel.'), findsOneWidget);
    expect(librariesOf(session), contains('aws'));
  });

  testWidgets('without the paid plan the offer comes first and nothing is '
      'fetched', (tester) async {
    final plan = PlanStore.memory(bridge: ScriptedBridge());
    await openAws(tester, (_) => zipAnswer(awsZip), plan: plan);
    await tapKey(tester, 'pack:download');
    await frames(tester, 12);
    expect(find.byType(PlusSheet), findsOneWidget);
    expect(find.text('Importing libraries is part of Formea+'), findsOneWidget);
    Navigator.of(tester.element(find.byType(PlusSheet))).pop();
    await frames(tester, 12);
    expect(client.requests, isEmpty);
    expect(services.packs.isImported('aws'), isFalse);
    expect(key('pack:progress'), findsNothing);
  });

  for (final language in testLanguages) {
    testWidgets('lays out without overflow at 320 px, $language', (
      tester,
    ) async {
      final body = StreamController<List<int>>();
      addTearDown(body.close);
      var fail = false;
      await openAws(
        tester,
        (_) {
          if (fail) throw http.ClientException('offline');
          return http.StreamedResponse(
            body.stream,
            200,
            contentLength: awsZip.length,
          );
        },
        width: 320,
        language: language,
      );
      expect(tester.takeException(), isNull);
      expect(overflowingFlexes(tester), isEmpty);

      await tapKey(tester, 'pack:download');
      body.add(awsZip.sublist(0, 16));
      await frames(tester);
      expect(key('pack:progress'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(overflowingFlexes(tester), isEmpty);

      await tapKey(tester, 'pack:cancel');
      fail = true;
      await tapKey(tester, 'pack:download');
      expect(key('pack:problem'), findsOneWidget);
      await reveal(tester, 'pack:choose');
      expect(tester.takeException(), isNull);
      expect(overflowingFlexes(tester), isEmpty);
    });
  }
}
