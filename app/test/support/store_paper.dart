import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart' show FlutterTextMeasurer;

import 'handwriting.dart';
import 'store_docs.dart' show Say;

const Vec2 a4 = Vec2(595.28, 841.89);

const double _rule = 8 * 72 / 25.4;
const double _head = 841.89 * 0.09;
const double _cue = 595.28 * 0.3;
double _ruleY(int k) => _head + k * _rule;

const ColorValue _navy = ColorValue(0xFF1F2A44);
const ColorValue _blue = ColorValue(0xFF2F6FED);
const ColorValue _red = ColorValue(0xFFE5484D);
const ColorValue _violet = ColorValue(0xFF7C4DDB);

EditorController buildMitosisNotebook(
  Say t,
  ShapeRegistry shapes, {
  String? cover,
  ColorValue? coverColor,
  String pageName = 'Page 1',
  String layerName = 'Layer 1',
}) {
  final c = EditorController(
    document: notebookDocument(
      title: t('Biology', 'Biología'),
      size: a4,
      paper: 'cornell',
      cover: cover,
      coverColor: coverColor,
      pageName: pageName,
      layerName: layerName,
    ),
    shapes: shapes,
    textMeasurer: FlutterTextMeasurer(),
  );
  final hand = Handwriting(seed: 3);
  const unit = 0.74;
  const notesX = _cue + 14;
  const notesW = 595.28 - notesX - 22;

  ({List<HandStroke> strokes, double end}) write(
    String text,
    int row, {
    double x = notesX,
    double width = notesW,
    double size = unit,
    double lift = 3.5,
  }) {
    final natural = Handwriting.widthOf(text, size);
    final u = natural > width ? size * width / natural : size;
    return hand.line(text, x: x, baseline: _ruleY(row) - lift, unit: u);
  }

  final notes = <HandStroke>[];
  final cues = <HandStroke>[];
  final marks = <HandStroke>[];
  final highlights = <HandStroke>[];

  final title = hand.line(
    t('Cell division: Mitosis', 'División celular: Mitosis'),
    x: 26,
    baseline: _head - 22,
    unit: 1.05,
  );
  cues.addAll(title.strokes);
  marks.add(
    hand.freehand([
      const Vec2(26, _head - 14),
      Vec2((26 + title.end) / 2, _head - 15.5),
      Vec2(title.end + 4, _head - 13),
    ], wobble: 0.5),
  );
  notes.addAll(
    hand
        .line(t('Dec 8', '8 dic'), x: 500, baseline: _head - 22, unit: 0.8)
        .strokes,
  );

  final lines = <int, String>{
    1: t(
      'Mitosis: one cell divides into two',
      'Mitosis: una célula se divide en dos',
    ),
    2: t('identical daughter cells.', 'células hijas idénticas.'),
    3: t(
      'Used for growth and repair of tissue.',
      'Sirve para crecer y reparar tejidos.',
    ),
    5: t(
      '1. Prophase: chromosomes condense',
      '1. Profase: los cromosomas se condensan',
    ),
    6: t(
      '2. Metaphase: they line up in the middle',
      '2. Metafase: se alinean en el centro',
    ),
    7: t(
      '3. Anaphase: sister chromatids split',
      '3. Anafase: se separan las cromátidas',
    ),
    8: t(
      '4. Telophase: two new nuclei form',
      '4. Telofase: se forman dos núcleos',
    ),
    10: t(
      'Then cytokinesis splits the cytoplasm.',
      'Luego la citocinesis divide el citoplasma.',
    ),
    23: t(
      '46 chromosomes in: 46 in each new cell.',
      '46 cromosomas: 46 en cada célula hija.',
    ),
    24: t(
      'Errors here can lead to cancer.',
      'Un error aquí puede causar cáncer.',
    ),
  };
  final ends = <int, double>{};
  for (final MapEntry(key: row, value: text) in lines.entries) {
    final l = write(text, row);
    notes.addAll(l.strokes);
    ends[row] = l.end;
  }

  final cueLines = <int, String>{
    1: t('What is it?', 'Qué es'),
    3: t('Why?', 'Para qué'),
    5: t('The phases', 'Las fases'),
    6: '(PMAT)',
    15: t('Metaphase', 'Metafase'),
    16: t('sketch', 'dibujo'),
    23: t('Count', 'Cuenta'),
  };
  for (final MapEntry(key: row, value: text) in cueLines.entries) {
    cues.addAll(write(text, row, x: 20, width: _cue - 34, size: 0.8).strokes);
  }

  for (final row in [1, 2]) {
    final y = _ruleY(row) - 9;
    highlights.add(
      hand.freehand([
        Vec2(notesX - 2, y + 0.6),
        Vec2((notesX + ends[row]!) / 2, y - 0.4),
        Vec2(ends[row]! + 2, y + 0.5),
      ], wobble: 0.4),
    );
  }
  final underlineEnd =
      notesX + Handwriting.widthOf(t('2. Metaphase', '2. Metafase'), unit) + 2;
  marks.add(
    hand.freehand([
      Vec2(notesX + 18, _ruleY(6) + 2),
      Vec2((notesX + underlineEnd) / 2 + 8, _ruleY(6) + 3.2),
      Vec2(underlineEnd + 6, _ruleY(6) + 1.6),
    ], wobble: 0.4),
  );

  final sketch = <HandStroke>[];
  final chromosomes = <HandStroke>[];
  const cx = notesX + 190, cy = 444.0, rx = 118.0, ry = 80.0;
  sketch.add(
    hand.freehand([
      for (var k = 0; k <= 48; k++)
        Vec2(
          cx + rx * math.cos(k / 48 * 2 * math.pi + 0.3) + (k > 44 ? 4 : 0),
          cy + ry * math.sin(k / 48 * 2 * math.pi + 0.3),
        ),
    ], wobble: 1.2),
  );
  const poleL = Vec2(cx - 92, cy), poleR = Vec2(cx + 92, cy);
  for (final pole in [poleL, poleR]) {
    for (var k = 0; k < 6; k++) {
      final a = k / 6 * 2 * math.pi;
      sketch.add(
        hand.freehand([
          pole + Vec2(3 * math.cos(a), 3 * math.sin(a)),
          pole + Vec2(11 * math.cos(a), 11 * math.sin(a)),
        ], wobble: 0.3),
      );
    }
  }
  const plate = [-48.0, -24.0, 0.0, 24.0, 48.0];
  for (final dy in plate) {
    for (final pole in [poleL, poleR]) {
      final mid = Vec2((pole.x + cx) / 2, cy + dy * 0.55);
      sketch.add(
        hand.freehand([
          pole,
          mid,
          Vec2(cx + (pole.x < cx ? -6 : 6), cy + dy),
        ], wobble: 0.5),
      );
    }
    chromosomes
      ..add(
        hand.freehand([
          Vec2(cx - 9, cy + dy - 8),
          Vec2(cx + 9, cy + dy + 8),
        ], wobble: 0.4),
      )
      ..add(
        hand.freehand([
          Vec2(cx + 9, cy + dy - 8),
          Vec2(cx - 9, cy + dy + 8),
        ], wobble: 0.4),
      );
  }
  for (var y = cy - 66; y < cy + 62; y += 12) {
    sketch.add(hand.freehand([Vec2(cx, y), Vec2(cx, y + 6)], wobble: 0.2));
  }
  final spindle = hand.line(
    t('spindle', 'huso'),
    x: cx + 72,
    baseline: _ruleY(12) - 3.5,
    unit: 0.72,
  );
  final plateLabel = hand.line(
    t('metaphase plate', 'placa metafásica'),
    x: cx - 40,
    baseline: _ruleY(21) - 3.5,
    unit: 0.72,
  );
  marks
    ..addAll(spindle.strokes)
    ..addAll(plateLabel.strokes)
    ..add(
      hand.freehand(const [
        Vec2(cx + 84, cy - 92),
        Vec2(cx + 54, cy - 36),
      ], wobble: 0.3),
    )
    ..add(
      hand.freehand(const [
        Vec2(cx + 20, cy + 84),
        Vec2(cx + 4, cy + 66),
      ], wobble: 0.3),
    );

  final summary = [
    t(
      'Summary: mitosis copies a cell in four phases (PMAT)',
      'Resumen: la mitosis copia una célula en 4 fases (PMAT)',
    ),
    t(
      'plus cytokinesis; both cells get the same DNA.',
      'y luego la citocinesis; ambas tienen el mismo ADN.',
    ),
  ];
  for (var i = 0; i < summary.length; i++) {
    notes.addAll(write(summary[i], 28 + i, x: 22, width: 595.28 - 50).strokes);
  }

  addInk(
    c,
    highlights,
    size: 15,
    color: const ColorValue(0xFFFFD93D),
    brush: InkBrush.highlighter,
  );
  addInk(c, notes, size: 1.9, color: _navy);
  addInk(c, cues, size: 2.1, color: _blue);
  addInk(c, marks, size: 1.8, color: _red);
  addInk(c, sketch, size: 1.6, color: _navy);
  addInk(c, chromosomes, size: 2.6, color: _violet);
  c
    ..clearSelection()
    ..history.clear();
  return c;
}
