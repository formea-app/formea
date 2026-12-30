import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_support.dart';

const int red = 0xFFFF0000;
const int blue = 0xFF0000FF;
const int green = 0xFF00C000;
const int cream = 0xFFFFF4D0;
const int desk = 0xFFE6E7EA;

final class FakeBackdrops extends ChangeNotifier implements PageBackdrops {
  ui.Image? image;
  final List<(String, int, double)> asked = [];

  @override
  ui.Image? imageFor(String assetId, int page, double widthPx) {
    asked.add((assetId, page, widthPx));
    return assetId == 'pdf' ? image : null;
  }

  @override
  Future<ui.Image?> load(String assetId, int page, double widthPx) async =>
      imageFor(assetId, page, widthPx);

  void ready(ui.Image i) {
    image = i;
    notifyListeners();
  }
}

Future<ui.Image> solid(int argb, int w, int h) {
  final r = ui.PictureRecorder();
  ui.Canvas(r).drawRect(
    ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    ui.Paint()..color = ui.Color(argb),
  );
  return r.endRecording().toImage(w, h);
}

EditorController twoSheets({String? template}) {
  final c = EditorController(
    document: notebookDocument(
      size: const Vec2(100, 120),
      paper: template,
      plainPaper: template == null,
      ids: SequentialIdGenerator(),
    ),
    shapes: StandardShapes.registry(),
    textMeasurer: FlutterTextMeasurer(),
    ids: SequentialIdGenerator(prefix: 'e'),
  );
  c
    ..insertShape(
      'basic.rect',
      center: const Vec2(70, 45),
      w: 60,
      h: 30,
      props: {K.fill: '#FF0000', K.stroke: 'none'},
    )
    ..moveSelectionBy(const Vec2(40, 0))
    ..run('page.add', {K.bg: '#FFF4D0'})
    ..insertShape(
      'basic.rect',
      center: const Vec2(25, 25),
      w: 30,
      h: 30,
      props: {K.fill: '#0000FF', K.stroke: 'none'},
    )
    ..clearSelection()
    ..pageId = c.document.pages.first.id;
  return c;
}

bool marked(Pixels px) {
  for (var y = 22; y < 138; y++) {
    for (var x = 52; x < 128; x++) {
      if (!px.near(x, y, 0xFFFFFFFF, tolerance: 3)) return true;
    }
  }
  return false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  Future<Pixels> frame(
    EditorController c, {
    int w = 200,
    int h = 420,
    PageBackdrops? backdrops,
    PaperArtCache? art,
  }) async {
    final view = ValueNotifier(const ViewTransform(origin: Vec2(-50, -20)));
    final sheets = ValueNotifier(SheetStrip.of(c));
    final cache = NodePictureCache(c.scene);
    final ownArt = art ?? PaperArtCache();
    final size = ui.Size(w.toDouble(), h.toDouble());
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    PaperPainter(
      document: c.document,
      sheets: sheets,
      view: view,
      art: ownArt,
      backdrops: backdrops,
      desk: const ui.Color(desk),
    ).paint(canvas, size);
    ScenePainter(
      scene: c.scene,
      page: c.pageId,
      view: view,
      cache: cache,
      sheets: sheets,
    ).paint(canvas, size);
    final image = await recorder.endRecording().toImage(w, h);
    final px = await Pixels.of(image);
    image.dispose();
    cache.dispose();
    if (art == null) ownArt.dispose();
    view.dispose();
    sheets.dispose();
    return px;
  }

  group('SheetStrip', () {
    test('lays the sheets out in the current page coordinates', () {
      final c = twoSheets();
      final s = SheetStrip.of(c)!;
      expect(s.sheets.map((e) => e.paper).toList(), [
        const Rect2.fromLTWH(0, 0, 100, 120),
        const Rect2.fromLTWH(0, 144, 100, 120),
      ]);
      expect(s.currentPaper, const Rect2.fromLTWH(0, 0, 100, 120));
      expect(s.addZone.top, 144 + 120 + 24);
      expect(s.visibleIn(const Rect2.fromLTRB(0, 130, 10, 140)), isEmpty);
      expect(s.visibleIn(const Rect2.fromLTRB(0, 100, 10, 200)).length, 2);
      expect(SheetStrip.of(TestRigless.board()), isNull);
    });
  });

  group('PaperPainter and ScenePainter on a strip', () {
    test(
      'desk, paper, clipping, a second sheet, shadow and add zone',
      () async {
        final c = twoSheets();
        final px = await frame(c);
        expect(px.near(10, 10, desk), isTrue, reason: 'desk');
        expect(px.near(55, 25, 0xFFFFFFFF), isTrue, reason: 'paper 1');
        expect(px.near(140, 60, red), isTrue, reason: 'content on paper');
        expect(px.near(180, 60, desk), isTrue, reason: 'clipped off the paper');
        expect(px.near(60, 260, cream), isTrue, reason: 'paper 2 colour');
        expect(px.near(70, 184, blue), isTrue, reason: 'content of sheet 2');
        final shadow = px.at(100, 143);
        expect(
          shadow != desk && (shadow & 0xFF) < (desk & 0xFF),
          isTrue,
          reason: 'shadow under sheet 1',
        );
        expect(
          px.near(100, 356, desk, tolerance: 20),
          isFalse,
          reason: 'add zone plus',
        );
        expect(px.near(100, 330, desk), isTrue, reason: 'inside the add zone');
      },
    );

    test('template pictures are recorded once and shared', () async {
      final c = twoSheets(template: 'ruled.wide');
      final pages = c.document.pages;
      c
        ..pageId = pages[1].id
        ..run('page.setPaper', {K.bg: null})
        ..pageId = pages[0].id;
      final art = PaperArtCache();
      final px = await frame(c, art: art);
      expect(art.length, 1, reason: 'one size, one colour, one template');
      expect(marked(px), isTrue, reason: 'the ruling shows on sheet 1');
      art.dispose();
      expect(
        recordPaperArt('nope', const Vec2(10, 10), ColorValue.white),
        isNull,
      );
    });

    test('a backdrop wins over the template; none shows plain paper', () async {
      final c = twoSheets(template: 'ruled.wide');
      c.run('page.setPaper', {K.paperAsset: 'pdf'});
      final fake = FakeBackdrops();
      var px = await frame(c, backdrops: fake);
      expect(marked(px), isFalse);
      expect(fake.asked.last.$1, 'pdf');
      expect(fake.asked.last.$3, 100);
      fake.ready(await solid(green, 10, 12));
      px = await frame(c, backdrops: fake);
      expect(px.near(100, 80, green), isTrue);
      fake.dispose();
    });
  });

  group('renderPageToImage of a sheet', () {
    test('renders the paper, clipped content and the paper colour', () async {
      final c = twoSheets();
      final image = await renderPageToImage(c.scene, c.pageId, pixelRatio: 1);
      expect(image.width, 100);
      expect(image.height, 120);
      final px = await Pixels.of(image);
      image.dispose();
      expect(px.near(5, 5, 0xFFFFFFFF), isTrue);
      expect(px.near(95, 45, red), isTrue);
      final second = await renderPageToImage(
        c.scene,
        c.document.pages[1].id,
        pixelRatio: 1,
      );
      final px2 = await Pixels.of(second);
      second.dispose();
      expect(px2.near(80, 100, cream), isTrue);
      expect(px2.near(25, 25, blue), isTrue);
    });

    test('awaits the backdrop', () async {
      final c = twoSheets()..run('page.setPaper', {K.paperAsset: 'pdf'});
      final fake = FakeBackdrops()..image = await solid(green, 10, 12);
      final image = await renderPageToImage(
        c.scene,
        c.pageId,
        pixelRatio: 1,
        backdrops: fake,
      );
      final px = await Pixels.of(image);
      image.dispose();
      expect(px.near(50, 20, green), isTrue);
      fake.dispose();
    });
  });

  group('LiveInkPainter on a sheet', () {
    test('clips the stroke to the current paper', () async {
      final c = twoSheets();
      final stroke = ValueNotifier<LiveStroke?>(
        const LiveStroke(
          samples: [InkSample(10, 60), InkSample(190, 60)],
          brush: InkBrush.pen,
          color: ColorValue(red),
          size: 8,
        ),
      );
      final view = ValueNotifier(const ViewTransform(origin: Vec2(-50, -20)));
      final sheets = ValueNotifier(SheetStrip.of(c));
      final recorder = ui.PictureRecorder();
      LiveInkPainter(
        stroke: stroke,
        view: view,
        sheets: sheets,
      ).paint(ui.Canvas(recorder), const ui.Size(300, 200));
      final image = await recorder.endRecording().toImage(300, 200);
      final px = await Pixels.of(image);
      image.dispose();
      expect(px.near(100, 80, red, tolerance: 30), isTrue);
      expect(px.at(200, 80) >> 24, 0, reason: 'off the paper');
      stroke.dispose();
      view.dispose();
      sheets.dispose();
    });
  });
}

abstract final class TestRigless {
  static EditorController board() => EditorController(
    document: Document.blank(ids: SequentialIdGenerator()),
    shapes: StandardShapes.registry(),
  );
}
