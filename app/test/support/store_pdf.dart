import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_app/pdf/pdf_engine.dart';
import 'package:board_app/pdf/pdf_import.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/templates/template_builder.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_view/board_view.dart' show FlutterTextMeasurer;

import 'handwriting.dart';
import 'store_docs.dart' show Say;
import 'store_paper.dart' show a4;

const ColorValue _red = ColorValue(0xFFE5484D);
const ColorValue _blue = ColorValue(0xFF2F6FED);

Future<Uint8List> buildOhmHandoutPdf(Say t, ShapeRegistry shapes) async {
  final c = EditorController(
    document: notebookDocument(title: 'handout', size: a4, plainPaper: true),
    shapes: shapes,
    textMeasurer: FlutterTextMeasurer(),
  );
  final b = TemplateBuilder(c);
  const left = 56.0, width = 595.28 - 2 * 56;
  NodeId text(
    String s,
    double x,
    double y,
    double w, {
    double size = 12,
    bool bold = false,
    String color = '#1F2328',
    String align = 'left',
  }) => b.shape(
    'basic.text',
    x,
    y,
    w: w,
    h: size * 1.5,
    text: s,
    props: {K.fontSize: size, K.bold: bold, K.tColor: color, K.tAlign: align},
  );

  text(
    t(
      'PHYS 102 · Electricity and circuits · Lecture 7',
      'FÍS 102 · Electricidad y circuitos · Clase 7',
    ),
    left,
    38,
    width,
    size: 9.5,
    color: '#6B7280',
  );
  text(t("Ohm's law", 'Ley de Ohm'), left, 62, width, size: 30, bold: true);
  text(
    t(
      'The current I through a conductor is directly proportional to the '
          'voltage V across it, as long as its temperature stays the same. '
          'The constant of proportionality is the resistance R, measured in '
          'ohms (Ω).',
      'La corriente I que atraviesa un conductor es directamente '
          'proporcional al voltaje V entre sus extremos, mientras su '
          'temperatura no cambie. La constante de proporcionalidad es la '
          'resistencia R, que se mide en ohmios (Ω).',
    ),
    left,
    112,
    width,
    size: 12,
  );
  b.shape(
    'basic.roundRect',
    192,
    196,
    w: 211,
    h: 64,
    text: 'V = I × R',
    props: {
      K.fill: '#EEF3FC',
      K.stroke: '#9DB4E0',
      K.fontSize: 28,
      K.bold: true,
    },
  );

  const l = 70.0, r = 270.0, top = 318.0, bottom = 450.0;
  final wire = {K.endMarker: 'none', K.strokeW: 2.0};
  b
    ..line(const Vec2(l, top), const Vec2(130, top), props: wire)
    ..line(const Vec2(210, top), const Vec2(r, top), props: wire)
    ..line(const Vec2(r, top), const Vec2(r, bottom), props: wire)
    ..line(const Vec2(r, bottom), const Vec2(l, bottom), props: wire)
    ..line(const Vec2(l, bottom), const Vec2(l, 384), props: wire)
    ..line(const Vec2(l, 374), const Vec2(l, top), props: wire)
    ..line(
      const Vec2(52, 374),
      const Vec2(88, 374),
      props: {...wire, K.strokeW: 2.5},
    )
    ..line(
      const Vec2(61, 384),
      const Vec2(79, 384),
      props: {...wire, K.strokeW: 5.0},
    )
    ..line(
      const Vec2(150, bottom + 14),
      const Vec2(196, bottom + 14),
      props: {K.endMarker: 'arrow', K.strokeW: 1.5},
    );
  b.shape(
    'basic.rect',
    130,
    top - 11,
    w: 80,
    h: 22,
    props: {K.strokeW: 2.0, K.fill: '#FFFFFF'},
  );
  text('R = 450 Ω', 126, top - 36, 120, size: 12, bold: true);
  text('9 V', 96, 370, 60, size: 12, bold: true);
  text('I', 168, bottom + 18, 30, size: 12, bold: true);

  const tx = 318.0, ty = 310.0, cw = 74.0, ch = 28.0;
  final rows = [
    [t('V (volts)', 'V (voltios)'), 'I (mA)', 'R (Ω)'],
    ['3', '6.7', '450'],
    ['6', '13.3', '450'],
    ['9', '20.0', '450'],
  ];
  for (var i = 0; i < rows.length; i++) {
    for (var k = 0; k < 3; k++) {
      b.shape(
        'basic.rect',
        tx + k * cw,
        ty + i * ch,
        w: cw,
        h: ch,
        text: rows[i][k],
        props: {
          K.fontSize: 11.5,
          K.bold: i == 0,
          K.fill: i == 0 ? '#E8EEF9' : '#FFFFFF',
          K.strokeW: 1.0,
          K.stroke: '#9AA4B2',
        },
      );
    }
  }
  text(
    t('Measured with the same resistor.', 'Medido con la misma resistencia.'),
    tx,
    ty + 4 * ch + 6,
    3 * cw,
    size: 9.5,
    color: '#6B7280',
  );

  text(
    t('Worked example', 'Ejemplo resuelto'),
    left,
    498,
    width,
    size: 16,
    bold: true,
  );
  text(
    t(
      'A 9 V battery is connected to a 450 Ω resistor. What current flows?',
      'Una pila de 9 V se conecta a una resistencia de 450 Ω. ¿Qué corriente circula?',
    ),
    left,
    526,
    width,
    size: 12,
  );
  text(
    'I = V / R = 9 V / 450 Ω = 0.02 A = 20 mA',
    left + 20,
    556,
    width,
    size: 14,
    bold: true,
  );
  text(t('Power', 'Potencia'), left, 600, width, size: 16, bold: true);
  text(
    t(
      'The power turned into heat is P = V × I = I² × R. In the example, '
          'P = 9 V × 0.02 A = 0.18 W.',
      'La potencia que se disipa en calor es P = V × I = I² × R. En el '
          'ejemplo, P = 9 V × 0.02 A = 0.18 W.',
    ),
    left,
    628,
    330,
    size: 12,
  );
  text(t('Exercises', 'Ejercicios'), left, 690, width, size: 16, bold: true);
  text(
    t(
      '1. A lamp draws 0.5 A at 12 V. Find R.\n'
          '2. What happens to I if R doubles?',
      '1. Una lámpara toma 0,5 A a 12 V. Halla R.\n'
          '2. ¿Qué le pasa a I si R se duplica?',
    ),
    left,
    718,
    330,
    size: 12,
  );
  text('7 / 12', left, 812, width, size: 9.5, color: '#6B7280', align: 'right');
  b.finish();
  try {
    return await PdfExporter.export(
      c.scene,
      fonts: await FlutterDocumentRenderer().fonts(),
    );
  } finally {
    c.dispose();
  }
}

Future<({Document document, AssetBlob asset})> importAnnotatedHandout(
  Say t,
  Uint8List pdf,
  PdfEngine engine,
  ShapeRegistry shapes, {
  required String title,
  String Function(int number)? pageName,
  String layerName = 'Layer 1',
}) async {
  final imported = await importPdf(
    pdf,
    engine: engine,
    title: title,
    fileName: '$title.pdf',
    pageName: pageName,
    layerName: layerName,
  );
  final c = EditorController(
    document: imported.document,
    shapes: shapes,
    textMeasurer: FlutterTextMeasurer(),
  );
  final hand = Handwriting(seed: 5);
  final glow = <HandStroke>[
    hand.freehand([
      const Vec2(56, 129.2),
      const Vec2(300, 128.6),
      const Vec2(540, 129.4),
    ], wobble: 0.3),
    hand.freehand([
      const Vec2(56, 144.9),
      const Vec2(190, 144.3),
      Vec2(double.parse(t('312', '398')), 144.8),
    ], wobble: 0.3),
    hand.freehand([
      const Vec2(72, 572.8),
      const Vec2(220, 572.2),
      const Vec2(356, 573),
    ], wobble: 0.3),
  ];
  addInk(
    c,
    glow,
    size: 15,
    color: const ColorValue(0xFFFFD93D),
    brush: InkBrush.highlighter,
  );
  final red = <HandStroke>[
    hand.freehand([
      for (var k = 0; k <= 44; k++)
        Vec2(
          297.5 + 138 * math.cos(k / 44 * 6.75 - 0.5),
          228 + 50 * math.sin(k / 44 * 6.75 - 0.5),
        ),
    ], wobble: 1.4),
    ...hand
        .line(t('exam!', 'examen'), x: 452, baseline: 214, unit: 0.95)
        .strokes,
    hand.freehand([
      const Vec2(30, 730),
      const Vec2(37, 739),
      const Vec2(50, 716),
    ], wobble: 0.4),
  ];
  addInk(c, red, size: 2.6, color: _red);
  final blue = <HandStroke>[
    ...hand.line('I = V / R', x: 448, baseline: 246, unit: 0.85).strokes,
    ...hand.line('R = V / I', x: 448, baseline: 272, unit: 0.85).strokes,
    ...hand
        .line(
          t('R = 24 ohms', 'R = 24 ohmios'),
          x: 70,
          baseline: 790,
          unit: 0.85,
        )
        .strokes,
  ];
  addInk(c, blue, size: 2.0, color: _blue);
  TemplateBuilder(c).sticky(
    410,
    590,
    size: 136,
    text: t(
      'Ask: why does R change with temperature?',
      'Preguntar: ¿por qué R cambia con la temperatura?',
    ),
    fill: '#FFE066',
  );
  c
    ..clearSelection()
    ..history.clear();
  final document = Document.fromNodes(c.document.toNodeList());
  c.dispose();
  return (document: document, asset: imported.asset);
}
