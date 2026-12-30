library;

import 'dart:io';

import 'package:board_core/board_core.dart' hide RichText;
import 'package:board_core/board_core.dart' as core show RichText;
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';

enum PreviewScene { diagram, board, sketch, notebook }

Map<String, Object?> _text(String s) => {
  K.text: core.RichText.plain(s).toJson(),
};

EditorController _make(Document doc, String prefix) => EditorController(
  document: doc,
  shapes: StandardShapes.registry(),
  textMeasurer: FlutterTextMeasurer(),
  ids: SequentialIdGenerator(prefix: prefix),
  settings: const EditorSettings(),
);

EditorController previewController(
  PreviewScene scene, {
  bool spanish = false,
  bool select = true,
}) {
  switch (scene) {
    case PreviewScene.notebook:
      return _notebook(spanish);
    case PreviewScene.diagram:
      final c = _make(
        Document.blank(
          profile: BoardProfile.diagram,
          ids: SequentialIdGenerator(),
        ),
        'e',
      );
      _fillDiagram(c, spanish, select);
      return c;
    case PreviewScene.board:
    case PreviewScene.sketch:
      final c = _make(
        Document.blank(
          profile: scene == PreviewScene.board
              ? BoardProfile.board
              : BoardProfile.sketch,
          ids: SequentialIdGenerator(),
        ),
        'e',
      );
      _fillBoard(c, spanish, select && scene == PreviewScene.board);
      if (scene == PreviewScene.sketch) _ink(c);
      return c;
  }
}

void _fillDiagram(EditorController c, bool es, bool select) {
  NodeId add(String shape, String en, String sp, double x, double y) =>
      c.insertShape(shape, center: Vec2(x, y), props: _text(es ? sp : en));
  final start = add('flow.terminator', 'Order received', 'Pedido', 240, 80);
  final check = add('flow.process', 'Validate order', 'Validar', 240, 220);
  final stock = add('flow.decision', 'In stock?', '¿Hay stock?', 240, 380);
  final db = add('flow.database', 'Orders', 'Pedidos', 520, 380);
  final invoice = add('flow.document', 'Invoice', 'Factura', 520, 220);
  final end = add('flow.terminator', 'Shipped', 'Enviado', 240, 540);
  for (final (a, b) in [
    (start, check),
    (check, stock),
    (stock, db),
    (check, invoice),
    (stock, end),
  ]) {
    c.insertConnector(BoundEndpoint(a), BoundEndpoint(b), select: false);
  }
  c.select(select ? [stock] : const []);
}

void _fillBoard(EditorController c, bool es, bool select) {
  c.insertShape(
    'basic.text',
    center: const Vec2(330, 60),
    w: 420,
    props: _text(es ? 'Ideas para el lanzamiento' : 'Launch ideas'),
  );
  final notes = [
    (es ? 'Vídeo corto de 30 s' : 'A 30 s video', 120.0, 200.0),
    (es ? 'Lista de espera' : 'Waiting list', 330.0, 200.0),
    (es ? 'Precio de lanzamiento' : 'Launch price', 540.0, 200.0),
    (es ? 'Entrevistar a 5 clientes' : 'Talk to 5 customers', 120.0, 400.0),
    (es ? 'Página de inicio nueva' : 'New home page', 330.0, 400.0),
  ];
  NodeId? last;
  for (final (label, x, y) in notes) {
    last = c.insertShape(
      'note.sticky',
      center: Vec2(x, y),
      props: _text(label),
    );
  }
  c.select(select ? [last!] : const []);
}

void _ink(EditorController c) {
  c.run('tool.pen');
  var pointer = 40;
  void stroke(List<Vec2> points) {
    pointer++;
    for (var i = 0; i < points.length; i++) {
      c.pointer(
        PointerInput(
          pointer: pointer,
          phase: i == 0
              ? PointerPhase.down
              : (i == points.length - 1 ? PointerPhase.up : PointerPhase.move),
          position: c.camera.toScreen(points[i]),
          buttons: i == points.length - 1 ? 0 : kPrimaryButton,
          timeMs: 16 * i,
        ),
      );
    }
  }

  stroke([
    for (var i = 0; i <= 24; i++)
      Vec2(80 + 22.0 * i, 520 + 30 * (i.isEven ? 1 : -1) * (i % 4) / 3),
  ]);
  stroke([for (var i = 0; i <= 20; i++) Vec2(640 - 4.0 * i, 80 + 18.0 * i)]);
}

EditorController _notebook(bool es) {
  final seed = _make(
    notebookDocument(
      title: es ? 'Física' : 'Physics',
      paper: 'ruled.wide',
      ids: SequentialIdGenerator(),
    ),
    'e',
  );
  final titles = es
      ? const ['Clase 3: fuerzas', 'Las tres leyes', 'Dudas del viernes']
      : const ['Lecture 3: forces', "Newton's three laws", 'Questions'];
  for (var i = 0; i < titles.length; i++) {
    if (i > 0) seed.run('page.add');
    seed
      ..insertShape(
        'basic.text',
        center: const Vec2(297, 52),
        w: 480,
        props: _text(titles[i]),
      )
      ..insertShape(
        'note.sticky',
        center: Vec2(400, 320 + 40.0 * i),
        props: _text(
          es ? 'Preguntar la ec. ${i + 3}' : 'Ask about eq. ${i + 3}',
        ),
      )
      ..insertShape(
        'basic.text',
        center: const Vec2(297, 800),
        w: 480,
        props: _text(
          es ? 'Última línea, hoja ${i + 1}' : 'Last line, page ${i + 1}',
        ),
      );
  }
  seed
    ..select(const [])
    ..run('page.goTo', 0);
  final doc = seed.document;
  seed.dispose();
  return _make(doc, 'f');
}

void addKubernetesPack(EditorController c) {
  final bytes = File(
    '../board_packs/assets/packs/k8s.boardpack',
  ).readAsBytesSync();
  final pack = StencilPack.decode(bytes);
  (c.shapes as MapShapeRegistry).addLibrary(
    pack.library,
    resolver: pack.resolve,
  );
}
