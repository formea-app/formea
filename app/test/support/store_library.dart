import 'dart:io';

import 'package:board_ai/board_ai.dart';
import 'package:board_app/app/app_services.dart';
import 'package:board_app/l10n/app_languages.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/pdf/pdf_backdrops.dart';
import 'package:board_app/pdf/plugin_pdf_engine.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/templates/template_builder.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart' show CoverDesigns;
import 'package:board_view/board_view.dart' show MemoryAssetImages;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_seed.dart';
import 'store_boards.dart';
import 'store_devices.dart';
import 'store_docs.dart';
import 'store_paper.dart';
import 'store_pdf.dart';
import 'store_words.dart';

final File storePdfium = File('build/native_assets/macos/libpdfium.dylib');

typedef StoreLibrary = Map<StoreScreen, String>;

Future<StoreLibrary> seedStoreLibrary(
  WidgetTester tester,
  AppServices services,
  ManualClock clock,
  String language,
  HomeSeed seed, {
  required bool tall,
  required bool narrow,
  required Future<Uint8List?> Function(EditorController c) preview,
  required bool home,
}) async {
  String t(String en, String spanish) => storeWord(language, en, spanish);
  final hand = handwrittenWords(language);
  String title(String en, String spanish, String shortEn, String shortEs) =>
      narrow ? t(shortEn, shortEs) : t(en, spanish);
  final l = lookupAppL10n(localeOfLanguage(language));
  final store = services.library;
  final shapes = services.packs.newRegistry();
  const palette = CoverDesigns.palette;
  final biology = await store.createSubject(
    t('Biology', 'Biología'),
    color: palette[2],
    icon: SubjectIcons.leaf,
  );
  final physics = await store.createSubject(
    t('Physics', 'Física'),
    color: palette[5],
    icon: SubjectIcons.atom,
  );
  final software = await store.createSubject(
    t('Software design', 'Diseño de software'),
    color: palette[3],
    icon: SubjectIcons.code,
  );
  final ids = <StoreScreen, String>{};
  Future<void> save(
    StoreScreen role,
    DateTime at,
    EditorController c, {
    String? subject,
    Map<String, AssetBlob> assets = const {},
    Uint8List? thumbnail,
  }) async {
    clock.advance(at.difference(clock.now()));
    final id = store.newId();
    final doc = c.document;
    await store.save(
      id,
      BoardCodec.encode(doc, assets: assets, modifiedAt: clock.now()),
      title: doc.root.title,
      profile: doc.root.profile,
      preview: thumbnail ?? await preview(c),
      cover: doc.root.cover,
      coverColor: doc.root.coverColor,
      fileUnder: subject,
    );
    ids[role] = id;
    c.dispose();
  }

  EditorController diagram(
    BoardProfile profile,
    String title,
    void Function(TemplateBuilder b) build,
  ) {
    final c = blankDocument(profile, title, shapes);
    final b = TemplateBuilder(c);
    build(b);
    b.finish();
    return c;
  }

  final board = diagram(
    BoardProfile.board,
    title('App launch', 'Lanzamiento', 'Launch', 'Ideas'),
    (b) => buildBrainstorm(b, t, tall: tall),
  );
  inkBrainstorm(board, hand, tall: tall);
  board
    ..clearSelection()
    ..history.clear();
  await save(StoreScreen.board, DateTime.utc(2026, 12, 9, 15, 20), board);
  await save(
    StoreScreen.cloud,
    DateTime.utc(2026, 12, 9, 18, 5),
    diagram(
      BoardProfile.diagram,
      title('Shop on K8s', 'Tienda K8s', 'K8s', 'K8s'),
      (b) => buildCloud(b, t),
    ),
    subject: software.id,
  );
  final notesApp = blankDocument(
    BoardProfile.diagram,
    title('Notes app', 'App de notas', 'Notes', 'Notas'),
    shapes,
  );
  if (home) {
    insertAiDiagram(notesApp, AiDiagram.tryParse(aiNotesAppAnswer(t)['data'])!);
    notesApp
      ..clearSelection()
      ..history.clear();
  }
  await save(
    StoreScreen.aiPrompt,
    DateTime.utc(2026, 12, 10, 8, 30),
    notesApp,
    subject: software.id,
  );
  ids[StoreScreen.aiDiagram] = ids[StoreScreen.aiPrompt]!;

  if (storePdfium.existsSync()) {
    final handout = title("Ohm's law", 'Ley de Ohm', 'Physics', 'Física');
    final engine = PluginPdfEngine();
    final made = (await tester.runAsync(() async {
      final bytes = await buildOhmHandoutPdf(hand, shapes);
      return importAnnotatedHandout(
        hand,
        bytes,
        engine,
        shapes,
        title: handout,
        pageName: l.importedPageName,
        layerName: l.defaultLayerName,
      );
    }))!;
    final c = EditorController(document: made.document, shapes: shapes);
    Uint8List? thumbnail;
    if (home) {
      thumbnail = await tester.runAsync<Uint8List?>(() async {
        final backdrops = PdfBackdrops(
          engine: engine,
          lookup: (id) => id == made.asset.id
              ? (bytes: made.asset.bytes, mime: made.asset.mime)
              : null,
        );
        await backdrops.load(made.asset.id, 0, 600);
        final png = await FlutterDocumentRenderer().previewWithBackdrops(
          c,
          MemoryAssetImages(),
          backdrops,
        );
        backdrops.dispose();
        return png;
      });
    }
    await save(
      StoreScreen.pdf,
      DateTime.utc(2026, 12, 10, 11, 45),
      c,
      subject: physics.id,
      assets: {made.asset.id: made.asset},
      thumbnail: thumbnail,
    );
  }
  await save(
    StoreScreen.uml,
    DateTime.utc(2026, 12, 10, 16, 10),
    diagram(
      BoardProfile.diagram,
      title('Shop UML', 'UML tienda', 'UML', 'UML'),
      (b) => buildUml(b, t, tall: tall),
    ),
    subject: software.id,
  );
  await save(
    StoreScreen.notebook,
    DateTime.utc(2026, 12, 11, 9, 40),
    buildMitosisNotebook(
      hand,
      shapes,
      cover: 'waves',
      coverColor: palette[2],
      pageName: l.defaultPageName,
      layerName: l.defaultLayerName,
    ),
    subject: biology.id,
  );
  clock.advance(DateTime.utc(2026, 12, 11, 10).difference(clock.now()));
  return ids;
}
