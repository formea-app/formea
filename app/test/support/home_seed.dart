import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/l10n/app_languages.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/templates/template_builder.dart';
import 'package:board_app/templates/templates.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';

import 'fakes.dart';
import 'store_words.dart';

typedef PreviewMaker = Future<Uint8List?> Function(EditorController c);

final class HomeSeed {
  HomeSeed(this.subjects, this.ids);

  final List<LibrarySubject> subjects;

  final Map<String, String> ids;

  LibrarySubject get maths => subjects[0];
  LibrarySubject get history => subjects[1];
  LibrarySubject get chemistry => subjects[2];
}

Future<HomeSeed> seedHome(
  AppServices services,
  ManualClock clock, {
  String language = 'en',
  PreviewMaker? preview,
}) async {
  final l = lookupAppL10n(localeOfLanguage(language));
  final store = services.library;
  String t(String en, String spanish) => storeWord(language, en, spanish);
  const palette = CoverDesigns.palette;
  final subjects = [
    await store.createSubject(
      t('Maths', 'Matemáticas'),
      color: palette[0],
      icon: SubjectIcons.calculator,
    ),
    await store.createSubject(
      t('History', 'Historia'),
      color: palette[4],
      icon: SubjectIcons.landmark,
    ),
    await store.createSubject(
      t('Chemistry', 'Química'),
      color: palette[1],
      icon: SubjectIcons.flask,
    ),
  ];
  final ids = <String, String>{};
  Future<void> save(
    String role,
    DateTime at,
    EditorController c, {
    String? subject,
    String? cover,
    ColorValue? coverColor,
  }) async {
    clock.advance(at.difference(clock.now()));
    final id = store.newId();
    final doc = c.document;
    await store.save(
      id,
      BoardCodec.encode(doc, modifiedAt: clock.now()),
      title: doc.root.title,
      profile: doc.root.profile,
      preview: await (preview ?? _tiny)(c),
      cover: cover,
      coverColor: coverColor,
      fileUnder: subject,
    );
    ids[role] = id;
    c.dispose();
  }

  EditorController notebook(String title, {String? cover, ColorValue? color}) {
    final c = EditorController(
      document: notebookDocument(
        title: title,
        cover: cover,
        coverColor: color,
        pageName: l.defaultPageName,
        layerName: l.defaultLayerName,
      ),
      shapes: StandardShapes.registry(),
    );
    _handwriting(TemplateBuilder(c), seed: title.length);
    return c;
  }

  EditorController template(String id, String title) {
    final tpl = documentTemplates.firstWhere((x) => x.id == id);
    final c = EditorController(
      document: Document.blank(
        profile: tpl.profile,
        pageName: l.defaultPageName,
        layerName: l.defaultLayerName,
      ),
      shapes: StandardShapes.registry(),
    );
    tpl.buildInto(c, l);
    c.document.apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: title}),
      ]),
    );
    return c;
  }

  await save(
    'exam',
    DateTime.utc(2026, 12, 2, 16),
    template('kanban', t('Exam plan', 'Plan de exámenes')),
  );
  await save(
    'cell',
    DateTime.utc(2026, 12, 5, 11),
    template('flowchart', t('Cell respiration', 'Respiración celular')),
    subject: subjects[2].id,
  );
  await save(
    'chemistry',
    DateTime.utc(2026, 12, 6, 18, 30),
    notebook(
      t('Organic Chemistry', 'Química orgánica'),
      cover: 'constellation',
      color: palette[6],
    ),
    cover: 'constellation',
    coverColor: palette[6],
    subject: subjects[2].id,
  );
  await save(
    'history',
    DateTime.utc(2026, 12, 7, 9, 15),
    notebook(
      t('Modern History', 'Historia moderna'),
      cover: 'marble',
      color: palette[4],
    ),
    cover: 'marble',
    coverColor: palette[4],
    subject: subjects[1].id,
  );
  await save(
    'quick',
    DateTime.utc(2026, 12, 8, 7, 40),
    notebook(l.quickPageTitle(DateTime.utc(2026, 12, 8))),
    subject: subjects[0].id,
  );
  await save(
    'calculus',
    DateTime.utc(2026, 12, 8, 9, 35),
    notebook(
      t('Calculus II', 'Cálculo II'),
      cover: 'mountains',
      color: palette[0],
    ),
    cover: 'mountains',
    coverColor: palette[0],
    subject: subjects[0].id,
  );
  clock.advance(DateTime.utc(2026, 12, 8, 10).difference(clock.now()));
  return HomeSeed(subjects, ids);
}

Future<Uint8List?> _tiny(EditorController c) async => tinyPng;

void _handwriting(TemplateBuilder b, {required int seed}) {
  final r = math.Random(seed);
  const left = 64.0;
  const rule = 25.5;
  const top = 75.8;
  List<Vec2> word(double x, double base, double length, double height) => [
    for (var i = 0; i <= length / 2.2; i++)
      Vec2(
        x + i * 2.2 + 2.4 * math.sin(i * 0.8),
        base - height * (0.5 + 0.5 * math.sin(i * 0.8 + 1.2)).abs(),
      ),
  ];
  void line(
    double base,
    double width, {
    double from = left,
    double size = 2,
    String? color,
  }) {
    var x = from;
    while (x < from + width) {
      final w = 26 + r.nextDouble() * 54;
      b.ink(word(x, base - 3, w, 9), size: size, color: color);
      x += w + 12;
    }
  }

  line(top + rule * 2, 220, size: 3.2, color: '#2F6FED');
  b.ink(
    [
      const Vec2(left, top + rule * 2 + 4),
      const Vec2(left + 230, top + rule * 2 + 4),
    ],
    size: 1.6,
    color: '#2F6FED',
  );
  for (var row = 4; row < 16; row++) {
    if (row == 9) continue;
    line(top + rule * row, 300 + r.nextDouble() * 150);
  }
  b.ink(
    [
      const Vec2(left + 40, top + rule * 9 - 22),
      const Vec2(left + 300, top + rule * 9 - 22),
      const Vec2(left + 300, top + rule * 9 + 8),
      const Vec2(left + 40, top + rule * 9 + 8),
      const Vec2(left + 40, top + rule * 9 - 22),
    ],
    size: 1.6,
    color: '#E5484D',
  );
  line(top + rule * 9, 200, from: left + 56, size: 2.4, color: '#E5484D');
}
