import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../render/test_support.dart';

const _red = ColorValue(0xFFE53935);
const _black = StrokeSpec(color: ColorValue.black, width: 3);

TestBoard _board() {
  final b = TestBoard();
  b.shape(
    ShapeNode.createProps(
      x: 40,
      y: 40,
      w: 200,
      h: 120,
      fill: const SolidFill(ColorValue(0xFFFFE082)),
      stroke: _black,
      text: RichText.plain('Hello video'),
      textStyle: const TextStyleSpec(fontSize: 20),
    ),
  );
  b.add(
    NodeKind.ink,
    InkNode.createProps(
      x: 300,
      y: 60,
      w: 200,
      h: 100,
      color: _red,
      size: 6,
      samples: const [InkSample(0, 0), InkSample(100, 100), InkSample(200, 0)],
    ),
  );
  b.add(
    NodeKind.connector,
    ConnectorNode.createProps(
      from: const FreeEndpoint(Vec2(40, 260)),
      to: const FreeEndpoint(Vec2(500, 260)),
      endMarker: Marker.arrow,
      stroke: _black,
    ),
  );
  return b;
}

RevealVideo _video(
  TestBoard b, {
  double duration = 15,
  int width = 480,
  int height = 270,
  VideoHandStyle hand = VideoHandStyle.none,
  VideoBoard board = VideoBoard.whiteboard,
  bool follow = false,
  String? watermark,
  String? endCard,
}) => RevealVideo.ofPage(
  scene: b.scene,
  page: b.page,
  plan: planReveal(b.scene, b.page, duration: duration),
  width: width,
  height: height,
  hand: hand,
  board: board,
  followCamera: follow,
  watermark: watermark,
  endCard: endCard,
  text: b.measurer,
);

final ui.Offset _along = ui.Offset(
  math.cos(videoPenAngle),
  -math.sin(videoPenAngle),
);

bool _isWhite(int argb) => (argb & 0xFFFFFF) == 0xFFFFFF;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  test('at the start the page is empty', () async {
    final v = _video(_board(), hand: const VideoHandStyle());
    final image = await renderRevealFrame(v, 0);
    final px = await Pixels.of(image);
    expect(image.width, 480);
    expect(image.height, 270);
    expect(px.count(0, 0, 480, 270, (c) => !_isWhite(c)), 0);
    image.dispose();
  });

  test('at the end the frame is the PNG export of the page', () async {
    final b = _board();
    final v = _video(b, hand: const VideoHandStyle());
    final last = (v.plan.frameCount(30) - 1) / 30;
    final frame = await Pixels.of(await renderRevealFrame(v, last));
    final export = await Pixels.of(
      await renderPageToImage(
        b.scene,
        b.page,
        area: v.framing.visibleRect,
        pixelRatio: v.framing.scale,
        background: ColorValue.white,
        text: b.measurer,
      ),
    );
    final w = math.min(frame.width, export.width);
    final h = math.min(frame.height, export.height);
    var differ = 0, drawn = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (!_isWhite(export.at(x, y))) drawn++;
        if (!frame.near(x, y, export.at(x, y), tolerance: 6)) differ++;
      }
    }
    expect(drawn, greaterThan(2000), reason: 'the page has content');
    expect(
      differ,
      lessThanOrEqualTo(w * h ~/ 1000),
      reason: '$differ pixels differ',
    );
  });

  test('half-way through a stroke: the start is drawn, the rest is not, '
      'and the pen tip is where the line ends', () async {
    final b = TestBoard();
    b.add(
      NodeKind.ink,
      InkNode.createProps(
        x: 0,
        y: 100,
        w: 400,
        h: 1,
        bh: 1,
        color: ColorValue.black,
        size: 8,
        samples: const [InkSample(0, 0), InkSample(400, 0)],
      ),
    );
    b.shape(ShapeNode.createProps(x: 0, y: 300, w: 400, h: 40, stroke: _black));
    final bare = _video(b);
    final trace = bare.plan.steps.first.phaseOf(RevealPhaseKind.trace)!;
    final t = trace.start + trace.duration / 2;

    final tip = bare.tipAt(t)!;
    expect(tip.y, closeTo(100, 0.5));
    expect(tip.x, closeTo(200, 2));

    final f = bare.framing;
    final px = await Pixels.of(await renderRevealFrame(bare, t));
    final y = f.toFrame(const Vec2(0, 100)).dy.round();
    int xAt(double pageX) => f.toFrame(Vec2(pageX, 100)).dx.round();
    expect(px.at(xAt(60), y) & 0xFFFFFF, lessThan(0x404040), reason: 'drawn');
    expect(_isWhite(px.at(xAt(340), y)), isTrue, reason: 'not drawn yet');

    final withPen = _video(
      b,
      hand: const VideoHandStyle(
        kind: VideoHandKind.tool,
        tool: VideoTool.marker,
      ),
    );
    final pen = await Pixels.of(await renderRevealFrame(withPen, t));
    final o = f.toFrame(tip);
    final size = videoHandSize * math.min(withPen.width, withPen.height);
    final up = o + _along * (0.04 * size);
    final down = o - _along * (0.04 * size);
    expect(
      pen.at(up.dx.round(), up.dy.round()) & 0xFFFFFF,
      lessThan(0x606060),
      reason: hex(pen.at(up.dx.round(), up.dy.round())),
    );
    expect(
      pen.at(down.dx.round(), down.dy.round()),
      px.at(down.dx.round(), down.dy.round()),
    );
  });

  test('the pen comes in, follows the steps and leaves', () {
    final v = _video(_board(), hand: const VideoHandStyle());
    final plan = v.plan;
    final outside = v.framing.toFrame(v.tipAt(0)!);
    expect(outside.dx, greaterThan(v.width.toDouble()));
    final inFrame = v.framing.toFrame(v.tipAt(plan.lead)!);
    expect(inFrame.dx, inInclusiveRange(0, v.width));
    ui.Offset? last;
    for (var i = 0; i < plan.frameCount(30); i++) {
      final tip = v.tipAt(i / 30);
      if (tip == null) {
        expect(i / 30, greaterThanOrEqualTo(plan.drawEnd));
        last = null;
        continue;
      }
      final o = v.framing.toFrame(tip);
      if (last != null) {
        expect((o - last).distance, lessThan(v.width / 5), reason: 'frame $i');
      }
      last = o;
    }
    expect(v.tipAt(plan.drawEnd + videoHandExit), isNull);
    expect(v.isStill(plan.drawEnd + 1, plan.duration), isTrue);
    expect(v.isStill(plan.drawEnd, plan.duration), isFalse);
  });

  test('text is written in its final place, from left to right', () async {
    final b = TestBoard();
    b.shape(
      ShapeNode.createProps(
        x: 0,
        y: 0,
        w: 400,
        h: 80,
        stroke: StrokeSpec.none,
        text: RichText.plain('MMMMMMMMMM'),
        textStyle: const TextStyleSpec(fontSize: 40),
      ),
    );
    final v = _video(b);
    final text = v.plan.steps.single.phaseOf(RevealPhaseKind.text)!;
    Future<int> inked(double t) async {
      final px = await Pixels.of(await renderRevealFrame(v, t));
      return px.count(0, 0, v.width, v.height, (c) => !_isWhite(c));
    }

    final half = await inked(text.start + text.duration * 0.55);
    final all = await inked(v.plan.duration - 0.01);
    expect(all, greaterThan(500));
    expect(half, inInclusiveRange(all * 0.35, all * 0.7));
  });

  test(
    'a sheet: the paper is there from the start, the desk around it',
    () async {
      final b = TestBoard();
      b.update(b.page, {K.paperW: 300, K.paperH: 400});
      b.shape(
        ShapeNode.createProps(
          x: 20,
          y: 20,
          w: 260,
          h: 360,
          fill: const SolidFill(_red),
        ),
      );
      final v = _video(b, width: 270, height: 480);
      final px = await Pixels.of(await renderRevealFrame(v, 0));
      final centre = v.framing.toFrame(const Vec2(150, 200));
      expect(px.at(centre.dx.round(), centre.dy.round()), 0xFFFFFFFF);
      expect(px.at(2, 2), videoDeskColor.argb);
      final end = await Pixels.of(
        await renderRevealFrame(v, v.plan.duration - 0.01),
      );
      expect(end.near(centre.dx.round(), centre.dy.round(), _red.argb), isTrue);
    },
  );

  test('the watermark is drawn in the bottom-right corner only', () async {
    final b = _board();
    final plain = await Pixels.of(await renderRevealFrame(_video(b), 0));
    final marked = await Pixels.of(
      await renderRevealFrame(_video(b, watermark: 'Made with Formea'), 0),
    );
    var changedCorner = 0, changedElsewhere = 0;
    for (var y = 0; y < 270; y++) {
      for (var x = 0; x < 480; x++) {
        if (plain.at(x, y) == marked.at(x, y)) continue;
        if (x > 240 && y > 200) {
          changedCorner++;
        } else {
          changedElsewhere++;
        }
      }
    }
    expect(changedCorner, greaterThan(50));
    expect(changedElsewhere, 0);
  });

  test('frames as RGBA bytes: four per pixel, opaque', () async {
    final v = _video(_board(), width: 64, height: 36);
    final bytes = await renderRevealFrameRgba(v, 5);
    expect(bytes.length, 64 * 36 * 4);
    for (var i = 3; i < bytes.length; i += 4) {
      expect(bytes[i], 255);
    }
  });

  group('parts', () {
    test('the first part of a stroke ends exactly at the share asked', () {
      final m = MeasuredSamples(const [
        InkSample(0, 0, pressure: 0),
        InkSample(10, 0, pressure: 1),
        InkSample(10, 10),
      ]);
      expect(m.length, 20);
      final half = m.start(0.25);
      expect(half.length, 2);
      expect(half.last.x, 5);
      expect(half.last.pressure, closeTo(0.5, 1e-9));
      expect(m.start(0), isEmpty);
      expect(m.start(1).length, 3);
      expect(m.pointAt(0.75), const Vec2(10, 5));
    });

    test('the first part of a path, contour after contour', () {
      final path = ui.Path()
        ..moveTo(0, 0)
        ..lineTo(10, 0)
        ..moveTo(0, 10)
        ..lineTo(10, 10);
      final m = MeasuredPath(path);
      expect(m.length, 20);
      expect(m.pointAt(0.25), const ui.Offset(5, 0));
      expect(m.pointAt(0.75), const ui.Offset(5, 10));
      expect(MeasuredPath(m.start(0.75)).length, closeTo(15, 1e-6));
      expect(identical(m.start(1), path), isTrue);
    });
  });
}
