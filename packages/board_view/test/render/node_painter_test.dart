import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_view/src/render/asset_images.dart';
import 'package:board_view/src/render/rasterizer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_shapes.dart';
import 'test_support.dart';

const int white = 0xFFFFFFFF;
const int red = 0xFFFF0000;
const int blue = 0xFF0000FF;
const int green = 0xFF00FF00;
const int black = 0xFF000000;

Future<Pixels> render(
  TestBoard b, {
  Rect2 area = const Rect2.fromLTRB(0, 0, 100, 100),
  ColorValue background = ColorValue.white,
  AssetImages? images,
  double ratio = 1,
}) async {
  final image = await renderPageToImage(
    b.scene,
    b.page,
    area: area,
    pixelRatio: ratio,
    background: background,
    images: images,
  );
  final px = await Pixels.of(image);
  image.dispose();
  return px;
}

int channel(int argb, int shift) => (argb >> shift) & 0xFF;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  test(
    'a shape: fill inside, background outside, stroke on the edge',
    () async {
      final b = TestBoard();
      b.shape(
        ShapeNode.createProps(
          x: 10,
          y: 10,
          w: 80,
          h: 60,
          fill: const SolidFill(ColorValue(red)),
          stroke: const StrokeSpec(color: ColorValue(blue), width: 4),
        ),
      );
      final px = await render(b);
      expect(px.near(50, 40, red), isTrue, reason: hex(px.at(50, 40)));
      expect(px.near(5, 5, white), isTrue);
      expect(px.near(95, 95, white), isTrue);
      expect(px.near(10, 40, blue), isTrue, reason: hex(px.at(10, 40)));
      expect(px.near(89, 40, blue), isTrue, reason: hex(px.at(89, 40)));
    },
  );

  test('a rotated shape covers its rotated box', () async {
    final b = TestBoard();
    b.shape(
      ShapeNode.createProps(
        x: 30,
        y: 40,
        w: 40,
        h: 20,
        rotation: 90,
        fill: const SolidFill(ColorValue(green)),
        stroke: StrokeSpec.none,
      ),
    );
    final px = await render(b);
    expect(px.near(50, 34, green), isTrue);
    expect(px.near(50, 66, green), isTrue);
    expect(px.near(35, 50, white), isTrue);
    expect(px.near(65, 50, white), isTrue);
  });

  test('opacity blends fill and stroke as one layer', () async {
    final b = TestBoard();
    b.shape(
      ShapeNode.createProps(
        x: 10,
        y: 10,
        w: 80,
        h: 80,
        opacity: 0.5,
        fill: const SolidFill(ColorValue(red)),
        stroke: const StrokeSpec(color: ColorValue(blue), width: 6),
      ),
    );
    final px = await render(b);
    final c = px.at(50, 50);
    expect(channel(c, 16), greaterThan(240));
    expect(channel(c, 8), inInclusiveRange(118, 138));
    final e = px.at(10, 50);
    expect(channel(e, 0), greaterThan(240), reason: hex(e));
    expect(channel(e, 16), inInclusiveRange(118, 138), reason: hex(e));
  });

  test('dashed and dash-dot strokes leave gaps along the edge', () async {
    for (final dash in [Dash.dashed, Dash.dashDot]) {
      final b = TestBoard();
      b.shape(
        ShapeNode.createProps(
          x: 10,
          y: 20,
          w: 80,
          h: 60,
          stroke: StrokeSpec(
            color: const ColorValue(black),
            width: 2,
            dash: dash,
          ),
        ),
      );
      final px = await render(b, ratio: 2);
      const row = 40;
      final inked = px.count(
        20,
        row,
        180,
        row + 1,
        (c) => channel(c, 16) < 100,
      );
      expect(inked, greaterThan(40), reason: '$dash');
      expect(inked, lessThan(150), reason: '$dash');
    }
  });

  test('the text of a shape is painted inside its box', () async {
    final b = TestBoard();
    b.shape(
      ShapeNode.createProps(
        x: 0,
        y: 0,
        w: 100,
        h: 100,
        stroke: StrokeSpec.none,
        text: RichText.plain('HHHH'),
        textStyle: const TextStyleSpec(fontSize: 20, color: ColorValue(black)),
      ),
    );
    final px = await render(b);
    var l = 100, t = 100, r = 0, bt = 0;
    for (var y = 0; y < 100; y++) {
      for (var x = 0; x < 100; x++) {
        if (channel(px.at(x, y), 16) < 128) {
          l = l < x ? l : x;
          r = r > x ? r : x;
          t = t < y ? t : y;
          bt = bt > y ? bt : y;
        }
      }
    }
    expect(r - l, greaterThan(30));
    expect((l + r) / 2, closeTo(50, 2));
    expect((t + bt) / 2, closeTo(50, 3));
  });

  test('flipping a shape mirrors its drawing, not its words', () async {
    Future<Pixels> paint({bool flipH = false, bool flipV = false}) {
      final b = TestBoard();
      b.shape(
        ShapeNode.createProps(
          x: 0,
          y: 0,
          w: 100,
          h: 100,
          flipH: flipH,
          flipV: flipV,
          stroke: StrokeSpec.none,
          text: RichText.plain('FF'),
          textAlign: HAlign.left,
          textVAlign: VAlign.top,
          textStyle: const TextStyleSpec(
            fontSize: 28,
            color: ColorValue(black),
          ),
        ),
      );
      return render(b);
    }

    final plain = await paint();
    final dark = plain.count(0, 0, 100, 100, (c) => channel(c, 16) < 128);
    expect(dark, greaterThan(100));
    expect(plain.count(50, 50, 100, 100, (c) => channel(c, 16) < 128), 0);
    for (final (flipH, flipV) in [(true, false), (false, true), (true, true)]) {
      final px = await paint(flipH: flipH, flipV: flipV);
      var different = 0;
      for (var y = 0; y < 100; y++) {
        for (var x = 0; x < 100; x++) {
          if ((channel(px.at(x, y), 16) - channel(plain.at(x, y), 16)).abs() >
              24) {
            different++;
          }
        }
      }
      expect(different, 0, reason: 'flipH $flipH flipV $flipV');
    }
  });

  test('compartment rules run across the whole text box', () async {
    final b = TestBoard();
    final id = b.shape(
      ShapeNode.createProps(
        x: 0,
        y: 0,
        w: 100,
        h: 100,
        shape: 'uml.class',
        stroke: const StrokeSpec(color: ColorValue(blue), width: 1),
        text: RichText.plain('A\n---\nb'),
        textVAlign: VAlign.top,
      ),
    );
    final layout = b.scene.textLayout(b.node(id) as ShapeNode)!;
    final y = (layout.origin.y + layout.result.ruleOffsets.single).floor();
    final px = await render(b, ratio: 1);
    for (final x in [3, 50, 96]) {
      final c = px.at(x, y);
      expect(channel(c, 0), greaterThan(150), reason: 'x $x: ${hex(c)}');
      expect(channel(c, 16), lessThan(180), reason: 'x $x: ${hex(c)}');
    }
  });

  test('turned text reads bottom to top, centred in its band', () async {
    final b = TestBoard(shapes: testRegistry());
    b.shape(
      ShapeNode.createProps(
        x: 0,
        y: 0,
        w: 100,
        h: 200,
        shape: 'test.lane',
        stroke: StrokeSpec.none,
        text: RichText.plain('LLL'),
        textStyle: const TextStyleSpec(fontSize: 16, color: ColorValue(black)),
        textPadding: 0,
      ),
    );
    final px = await render(b, area: const Rect2.fromLTRB(0, 0, 100, 200));
    bool ink(int c) => channel(c, 16) < 128;
    var l = 100, t = 200, r = 0, bt = 0;
    for (var y = 0; y < 200; y++) {
      for (var x = 0; x < 100; x++) {
        if (ink(px.at(x, y))) {
          l = l < x ? l : x;
          r = r > x ? r : x;
          t = t < y ? t : y;
          bt = bt > y ? bt : y;
        }
      }
    }
    expect(r, lessThan(30));
    expect(bt - t, greaterThan(2 * (r - l)));
    expect((l + r) / 2, closeTo(15, 3));
    expect((t + bt) / 2, closeTo(100, 3));
    final width = r - l + 1;
    final bottomRow = px.count(l, bt - 1, r + 1, bt + 1, ink) / 2;
    final topRow = px.count(l, t, r + 1, t + 2, ink) / 2;
    expect(bottomRow, greaterThan(width * 0.7));
    expect(topRow, lessThan(width * 0.4));
    expect(px.count(l + width ~/ 2, t, r + 1, t + 2, ink), greaterThan(0));
  });

  test('art details: own gradient, flat colour and even-odd hole', () async {
    final b = TestBoard(shapes: testRegistry());
    b.shape(
      ShapeNode.createProps(
        x: 0,
        y: 0,
        w: 100,
        h: 100,
        shape: 'test.art',
        fill: const SolidFill(ColorValue(black)),
        stroke: const StrokeSpec(color: ColorValue(black), width: 8),
      ),
    );
    final px = await render(b);
    final left = px.at(2, 10), right = px.at(97, 10), mid = px.at(50, 10);
    expect(channel(left, 16), greaterThan(230), reason: hex(left));
    expect(channel(left, 0), lessThan(25), reason: hex(left));
    expect(channel(right, 0), greaterThan(230), reason: hex(right));
    expect(channel(right, 16), lessThan(25), reason: hex(right));
    expect(channel(mid, 16), inInclusiveRange(90, 165), reason: hex(mid));
    expect(px.near(30, 50, green), isTrue, reason: hex(px.at(30, 50)));
    final hole = px.at(50, 50);
    expect(channel(hole, 8), lessThan(30), reason: hex(hole));
    expect(px.count(0, 0, 100, 100, (c) => c == black), 0);
  });

  test(
    'connector markers: filled with the stroke, hollow with the background',
    () async {
      for (final (marker, hollow) in [
        (Marker.triangle, false),
        (Marker.triangleOpen, true),
      ]) {
        final b = TestBoard();
        b.add(
          NodeKind.connector,
          ConnectorNode.createProps(
            from: const FreeEndpoint(Vec2(10, 50)),
            to: const FreeEndpoint(Vec2(90, 50)),
            endMarker: marker,
            stroke: const StrokeSpec(color: ColorValue(black), width: 4),
          ),
        );
        final px = await render(b, ratio: 2);
        expect(channel(px.at(80, 100), 16), lessThan(60));
        final inside = px.at(156, 100);
        if (hollow) {
          expect(
            px.near(156, 100, white, tolerance: 30),
            isTrue,
            reason: hex(inside),
          );
        } else {
          expect(channel(inside, 16), lessThan(60), reason: hex(inside));
        }
        expect(px.near(186, 100, white, tolerance: 30), isTrue);
      }
    },
  );

  test('connector labels sit on a background plate', () async {
    final b = TestBoard();
    b.add(
      NodeKind.connector,
      ConnectorNode.createProps(
        from: const FreeEndpoint(Vec2(0, 50)),
        to: const FreeEndpoint(Vec2(100, 50)),
        endMarker: Marker.none,
        stroke: const StrokeSpec(color: ColorValue(red), width: 2),
        text: RichText.plain('label'),
        textStyle: const TextStyleSpec(fontSize: 12, color: ColorValue(blue)),
      ),
    );
    final px = await render(b, ratio: 2);
    expect(px.near(10, 100, red, tolerance: 40), isTrue);
    final plateRow = px.count(
      80,
      99,
      120,
      101,
      (c) => channel(c, 16) > 200 && channel(c, 8) < 80,
    );
    expect(plateRow, 0);
    expect(
      px.count(
        70,
        85,
        130,
        115,
        (c) => channel(c, 0) > 150 && channel(c, 16) < 100,
      ),
      greaterThan(10),
    );
  });

  test('ink is one filled outline; the highlighter is translucent', () async {
    final b = TestBoard();
    const samples = [InkSample(0, 10), InkSample(40, 10), InkSample(80, 10)];
    b.add(
      NodeKind.ink,
      InkNode.createProps(
        x: 10,
        y: 40,
        w: 80,
        h: 20,
        size: 6,
        color: const ColorValue(black),
        samples: samples,
      ),
    );
    b.add(
      NodeKind.ink,
      InkNode.createProps(
        x: 10,
        y: 70,
        w: 80,
        h: 20,
        size: 10,
        brush: InkBrush.highlighter,
        color: const ColorValue(red),
        samples: samples,
      ),
    );
    final px = await render(b);
    expect(
      px.near(50, 50, black, tolerance: 30),
      isTrue,
      reason: hex(px.at(50, 50)),
    );
    expect(px.near(50, 58, white), isTrue);
    final h = px.at(50, 80);
    expect(channel(h, 16), greaterThan(240), reason: hex(h));
    expect(channel(h, 8), inInclusiveRange(140, 190), reason: hex(h));
  });

  test(
    'images: decoded, cropped and clipped; placeholder when missing',
    () async {
      final images = MemoryAssetImages();
      images.putImage('pic', await _twoColourImage());
      final b = TestBoard();
      b.add(
        NodeKind.image,
        ImageNode.createProps(
          x: 0,
          y: 0,
          w: 40,
          h: 40,
          asset: 'pic',
          crop: const Rect2.fromLTRB(0.5, 0, 1, 1),
        ),
      );
      b.add(
        NodeKind.image,
        ImageNode.createProps(x: 50, y: 0, w: 40, h: 40, asset: 'none'),
      );
      b.add(
        NodeKind.image,
        ImageNode.createProps(
          x: 0,
          y: 50,
          w: 40,
          h: 40,
          asset: 'pic',
          corner: 12,
        ),
      );
      final px = await render(b, images: images);
      expect(px.near(5, 20, blue), isTrue, reason: hex(px.at(5, 20)));
      expect(px.near(52, 2, 0xFFE8EAED), isTrue, reason: hex(px.at(52, 2)));
      expect(px.near(0, 50, white), isTrue, reason: hex(px.at(0, 50)));
      expect(px.near(10, 70, red), isTrue, reason: hex(px.at(10, 70)));
      images.dispose();
    },
  );

  test(
    'unknown kinds and unknown shape ids paint a dashed placeholder',
    () async {
      final b = TestBoard();
      b.add('futureThing', {K.x: 10, K.y: 10, K.w: 80, K.h: 30});
      b.shape(
        ShapeNode.createProps(x: 10, y: 55, w: 80, h: 30, shape: 'flow.future'),
      );
      final px = await render(b, ratio: 2);
      for (final top in [20, 110]) {
        final inked = px.count(
          20,
          top,
          180,
          top + 1,
          (c) => channel(c, 16) < 200,
        );
        expect(inked, greaterThan(30), reason: 'edge at $top');
        expect(inked, lessThan(150), reason: 'dashed edge at $top');
      }
      expect(
        px.count(22, 22, 120, 50, (c) => channel(c, 16) < 180),
        greaterThan(10),
      );
    },
  );

  test(
    'a missing icon leaves its label band free, with its name in the square',
    () async {
      final b = TestBoard();
      b.shape(
        ShapeNode.createProps(x: 10, y: 5, w: 64, h: 88, shape: 'aws.lambda'),
      );
      final px = await render(b, ratio: 2);
      int inked(int l, int t, int r, int bottom) =>
          px.count(l, t, r, bottom, (c) => channel(c, 16) < 200);
      expect(inked(20, 9, 148, 11), greaterThan(30), reason: 'top edge');
      expect(
        inked(20, 137, 148, 139),
        greaterThan(30),
        reason: 'bottom edge of the square',
      );
      expect(inked(20, 142, 148, 190), 0, reason: 'the band has no box');
      expect(
        inked(32, 56, 136, 92),
        greaterThan(10),
        reason: 'the name, in the middle',
      );
      expect(inked(32, 16, 136, 48), 0, reason: 'nothing in the corner');
    },
  );
}

Future<ui.Image> _twoColourImage() {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder)
    ..drawRect(
      const ui.Rect.fromLTWH(0, 0, 10, 10),
      ui.Paint()..color = const ui.Color(red),
    )
    ..drawRect(
      const ui.Rect.fromLTWH(10, 0, 10, 10),
      ui.Paint()..color = const ui.Color(blue),
    );
  return recorder.endRecording().toImage(20, 10);
}
