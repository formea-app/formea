import 'dart:typed_data';

import 'package:board_app/home/entry_card.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

Future<void> addDocument(
  LibraryStore store,
  String title, {
  bool favorite = false,
}) async {
  final doc = Document.blank(profile: BoardProfile.diagram)
    ..apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: title}),
      ]),
    );
  final id = store.newId();
  await store.save(
    id,
    BoardCodec.encode(doc, modifiedAt: DateTime.utc(2026)),
    title: title,
    profile: BoardProfile.diagram,
    preview: Uint8List.fromList(tinyPng),
  );
  if (favorite) await store.setFavorite(id, true);
}

void main() {
  for (final width in testWidths) {
    for (final language in testLanguages) {
      for (final withDocuments in [false, true]) {
        final name =
            '${width.toInt()} px, $language, '
            '${withDocuments ? 'with' : 'without'} documents';
        testWidgets('lays out without overflow: $name', (tester) async {
          final services = await memoryServices();
          if (withDocuments) {
            await addDocument(
              services.library,
              'A very long title for a document about the architecture of the platform',
              favorite: true,
            );
            await addDocument(services.library, 'Sprint');
          }
          await pumpApp(tester, services, width: width, language: language);
          await frames(tester);
          expect(tester.takeException(), isNull);
          expect(overflowingFlexes(tester), isEmpty);
          expect(
            find.byKey(const ValueKey('screen:largeTitle')),
            findsOneWidget,
          );
          for (final p in BoardProfile.values) {
            expect(find.byKey(ValueKey('home:new:${p.id}')), findsOneWidget);
          }
        });
      }
    }
  }

  testWidgets('the smallest phone has two books to a row, with two lines '
      'for a name', (tester) async {
    final services = await memoryServices();
    await addDocument(services.library, 'Thermodynamics');
    await addDocument(services.library, 'Organic chemistry');
    await pumpApp(tester, services, width: 320, language: 'es');
    await frames(tester);
    final cards = find.byType(EntryCard);
    expect(cards, findsNWidgets(2));
    expect(tester.getTopLeft(cards.first).dy, tester.getTopLeft(cards.last).dy);
    for (final title in ['Thermodynamics', 'Organic chemistry']) {
      final name = find.descendant(of: cards, matching: find.text(title));
      expect(tester.widget<Text>(name.last).maxLines, 2);
    }
  });

  testWidgets('a profile card opens a new document of that profile', (
    tester,
  ) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 1400);
    await tester.tap(find.byKey(const ValueKey('home:new:sketch')));
    await frames(tester);
    expect(shell.active!.document.root.profile, BoardProfile.sketch);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search filters the documents', (tester) async {
    final services = await memoryServices();
    await addDocument(services.library, 'Roadmap');
    await addDocument(services.library, 'Sprint');
    await pumpApp(tester, services, width: 1400);
    await tester.enterText(find.byKey(const ValueKey('home:search')), 'road');
    await frames(tester);
    expect(find.text('Roadmap'), findsOneWidget);
    expect(find.text('Sprint'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('home:search')), 'zzz');
    await frames(tester, 10);
    expect(find.text('Nothing matches “zzz”.'), findsOneWidget);
  });
}
