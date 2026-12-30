import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../render/test_support.dart';

const _black = StrokeSpec(color: ColorValue.black, width: 4);

RevealVideo _video(
  TestBoard b, {
  double duration = 15,
  int width = 360,
  int height = 640,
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

Future<Pixels> _frame(RevealVideo v, double t) async {
  final image = await renderRevealFrame(v, t);
  final px = await Pixels.of(image);
  image.dispose();
  return px;
}

double _luma(int argb) =>
    (0.2126 * ((argb >> 16) & 0xFF) +
        0.7152 * ((argb >> 8) & 0xFF) +
        0.0722 * (argb & 0xFF)) /
    255;

ui.Rect? _changed(Pixels a, Pixels b) {
  var l = a.width, t = a.height, r = -1, bottom = -1;
  for (var y = 0; y < a.height; y++) {
    for (var x = 0; x < a.width; x++) {
      if (a.at(x, y) == b.at(x, y)) continue;
      l = math.min(l, x);
      r = math.max(r, x);
      t = math.min(t, y);
      bottom = math.max(bottom, y);
    }
  }
  if (r < 0) return null;
  return ui.Rect.fromLTRB(l.toDouble(), t.toDouble(), r + 1.0, bottom + 1.0);
}

TestBoard _line() {
  final b = TestBoard();
  b.add(
    NodeKind.ink,
    InkNode.createProps(
      x: 0,
      y: 200,
      w: 400,
      h: 1,
      bh: 1,
      color: ColorValue.black,
      size: 8,
      samples: const [InkSample(0, 0), InkSample(400, 0)],
    ),
  );
  b.shape(ShapeNode.createProps(x: 0, y: 0, w: 400, h: 20, stroke: _black));
  b.shape(ShapeNode.createProps(x: 0, y: 380, w: 400, h: 20, stroke: _black));
  return b;
}

TestBoard _longPage() {
  final b = TestBoard();
  for (var i = 0; i < 3; i++) {
    b.shape(
      ShapeNode.createProps(
        x: i * 900.0,
        y: 0,
        w: 200,
        h: 120,
        stroke: _black,
        fill: const SolidFill(ColorValue(0xFFBBDEFB)),
      ),
    );
  }
  return b;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  group('the hand', () {
    for (final format in const [(360, 640), (640, 360), (480, 480)]) {
      final (w, h) = format;
      test('in a $w × $h frame it is about a quarter of the short side, '
          'below and beside the tip', () async {
        final b = _line();
        final bare = _video(b, width: w, height: h);
        final trace = bare.show.scenes.single.plan.steps.first.phaseOf(
          RevealPhaseKind.trace,
        )!;
        final t = trace.start + trace.duration * 0.4;
        final tip = bare.framing.toFrame(bare.tipAt(t)!);
        final without = await _frame(bare, t);
        final side = math.min(w, h);

        for (final left in [false, true]) {
          final withHand = await _frame(
            _video(
              b,
              width: w,
              height: h,
              hand: VideoHandStyle(leftHanded: left),
            ),
            t,
          );
          final box = _changed(without, withHand)!;
          expect(box.longestSide / side, inInclusiveRange(0.2, 0.34));
          if (left) {
            expect(box.right, lessThanOrEqualTo(tip.dx + 0.03 * side));
          } else {
            expect(box.left, greaterThanOrEqualTo(tip.dx - 0.03 * side));
          }
          final near = left ? box.right : box.left;
          expect((near - tip.dx).abs(), lessThan(0.03 * side));
          expect(box.bottom, greaterThan(tip.dy));
        }
      });
    }

    test('every tool has its tip on the drawing point', () async {
      final b = _line();
      final bare = _video(b, width: 480, height: 480);
      final trace = bare.plan.steps.first.phaseOf(RevealPhaseKind.trace)!;
      final t = trace.start + trace.duration * 0.4;
      final tip = bare.framing.toFrame(bare.tipAt(t)!);
      final without = await _frame(bare, t);
      for (final kind in [VideoHandKind.hand, VideoHandKind.tool]) {
        for (final tool in VideoTool.values) {
          final style = VideoHandStyle(kind: kind, tool: tool);
          final px = await _frame(
            _video(b, width: 480, height: 480, hand: style),
            t,
          );
          final box = _changed(without, px)!;
          expect((box.left - tip.dx).abs(), lessThan(6), reason: '$style');
          expect(box.left, greaterThan(tip.dx - 6), reason: '$style');
        }
      }
    });

    test(
      'skin tones and sleeves change the picture; "none" paints none',
      () async {
        final b = _line();
        final t = _video(b).plan.steps.first.start + 0.5;
        Future<Pixels> of(VideoHandStyle s) => _frame(_video(b, hand: s), t);
        final base = await of(const VideoHandStyle());
        final none = await of(VideoHandStyle.none);
        expect(_changed(base, none), isNotNull);
        for (var skin = 0; skin < VideoHandStyle.skinCount; skin++) {
          if (skin == VideoHandStyle.defaultSkin) continue;
          expect(
            _changed(base, await of(VideoHandStyle(skin: skin))),
            isNotNull,
          );
        }
        for (var sleeve = 1; sleeve < VideoHandStyle.sleeveCount; sleeve++) {
          expect(
            _changed(base, await of(VideoHandStyle(sleeve: sleeve))),
            isNotNull,
          );
        }
        expect(videoSleeveColor(VideoHandStyle.sleeveCount - 1), isNull);
        expect(
          const VideoHandStyle().copyWith(skin: 3),
          const VideoHandStyle(skin: 3),
        );
      },
    );
  });

  group('framing', () {
    test('wide content sits in the middle of a vertical frame', () async {
      final b = TestBoard();
      b.shape(
        ShapeNode.createProps(
          x: 100,
          y: 900,
          w: 800,
          h: 200,
          fill: const SolidFill(ColorValue.black),
        ),
      );
      final v = _video(b);
      final px = await _frame(v, v.duration - 0.01);
      var top = -1, bottom = -1;
      for (var y = 0; y < px.height; y++) {
        if (_luma(px.at(px.width ~/ 2, y)) < 0.5) {
          if (top < 0) top = y;
          bottom = y;
        }
      }
      expect(top, greaterThan(0));
      expect((top - (px.height - 1 - bottom)).abs(), lessThanOrEqualTo(1));
    });

    test('the mark keeps a band clear at the bottom', () {
      final b = TestBoard();
      b.shape(
        ShapeNode.createProps(x: 0, y: 0, w: 100, h: 1000, stroke: _black),
      );
      final plain = _video(b),
          marked = _video(b, watermark: 'Made with Formea');
      final bottom = b.scene.boundsOf(plain.plan.steps.single.id).bottomLeft;
      expect(
        marked.framing.toFrame(bottom).dy,
        lessThan(plain.framing.toFrame(bottom).dy - 0.03 * 360),
      );
    });

    test(
      'a small drawing on a large sheet is shown close, on the paper',
      () async {
        final b = TestBoard();
        b.update(b.page, {K.paperW: 600, K.paperH: 800});
        b.shape(
          ShapeNode.createProps(
            x: 40,
            y: 40,
            w: 150,
            h: 100,
            fill: const SolidFill(ColorValue(0xFFE53935)),
          ),
        );
        final v = _video(b);
        expect(v.framing.scale, greaterThan(1.5 * (360 * 0.88) / 600));
        final view = v.framing.visibleRect;
        expect(view.left, greaterThanOrEqualTo(-1e-6));
        expect(view.top, greaterThanOrEqualTo(-1e-6));
        final px = await _frame(v, 0);
        for (final (x, y) in [(1, 1), (358, 1), (1, 638), (358, 638)]) {
          expect(px.at(x, y), 0xFFFFFFFF);
        }
      },
    );
  });

  group('the camera', () {
    test('moves in on what is drawn and ends on the whole page', () {
      final b = _longPage();
      final v = _video(b, follow: true, duration: 30);
      final scene = v.scenes.single;
      expect(scene.camera.isMoving, isTrue);
      final plan = v.plan;
      for (final step in plan.steps) {
        final t = (step.start + step.end) / 2;
        final f = scene.framingAt(t);
        expect(f.scale, greaterThan(1.8 * v.framing.scale));
        final box = b.scene.boundsOf(step.id);
        final a = f.toFrame(box.topLeft), c = f.toFrame(box.bottomRight);
        expect(a.dx, greaterThanOrEqualTo(0));
        expect(c.dx, lessThanOrEqualTo(360));
        expect(a.dy, greaterThanOrEqualTo(0));
        expect(c.dy, lessThanOrEqualTo(640));
      }
      expect(scene.framingAt(plan.duration).scale, v.framing.scale);
      expect(scene.settledAt, greaterThan(plan.drawEnd));
      expect(v.isStill(plan.drawEnd + 0.2, plan.duration), isFalse);
      expect(v.isStill(scene.settledAt, plan.duration), isTrue);
    });

    test('the same moment is the same picture, twice', () async {
      final b = _longPage();
      final v = _video(b, follow: true, duration: 30);
      final t = v.scenes.single.camera.moves.first.start + 0.2;
      final one = await renderRevealFrameRgba(v, t);
      final two = await renderRevealFrameRgba(
        _video(b, follow: true, duration: 30),
        t,
      );
      expect(one, two);
    });

    test('switched off, the whole page is shown throughout', () {
      final v = _video(_longPage(), duration: 30);
      final scene = v.scenes.single;
      expect(scene.camera.isMoving, isFalse);
      expect(scene.framingAt(5).scale, v.framing.scale);
    });

    test('the pen stays in the frame while it draws', () {
      final b = _longPage();
      final v = _video(
        b,
        follow: true,
        duration: 30,
        hand: const VideoHandStyle(),
      );
      final scene = v.scenes.single;
      for (final step in v.plan.steps) {
        final trace = step.phaseOf(RevealPhaseKind.trace)!;
        for (final share in [0.3, 0.6, 0.9]) {
          final o = scene.frameTipAt(trace.start + trace.duration * share)!;
          expect(o.dx, inInclusiveRange(0, 360));
          expect(o.dy, inInclusiveRange(0, 640));
        }
      }
    });
  });

  group('boards', () {
    TestBoard board() {
      final b = TestBoard();
      b.shape(
        ShapeNode.createProps(
          x: 0,
          y: 0,
          w: 300,
          h: 200,
          fill: const SolidFill(ColorValue.white),
          stroke: const StrokeSpec(color: ColorValue.black, width: 12),
        ),
      );
      b.shape(
        ShapeNode.createProps(
          x: 0,
          y: 300,
          w: 300,
          h: 100,
          fill: const SolidFill(ColorValue.black),
        ),
      );
      return b;
    }

    Future<({Pixels px, RevealVideo v})> end(VideoBoard look) async {
      final v = _video(board(), board: look);
      return (px: await _frame(v, v.duration - 0.01), v: v);
    }

    int at(Pixels px, RevealVideo v, double x, double y) {
      final o = v.framing.toFrame(Vec2(x, y));
      return px.at(o.dx.round(), o.dy.round());
    }

    test('whiteboard: the page as it is', () async {
      final (:px, :v) = await end(VideoBoard.whiteboard);
      expect(px.at(2, 2), 0xFFFFFFFF);
      expect(_luma(at(px, v, 150, 350)), lessThan(0.05));
    });

    test('chalkboard: a dark green board, black ink as chalk', () async {
      final (:px, :v) = await end(VideoBoard.chalkboard);
      final corner = px.at(180, 8);
      expect(_luma(corner), lessThan(0.25));
      expect((corner >> 8) & 0xFF, greaterThan((corner >> 16) & 0xFF));
      final o = v.framing.toFrame(const Vec2(150, 350));
      var light = 0, total = 0;
      final tones = <int>{};
      for (var y = o.dy.round() - 12; y < o.dy.round() + 12; y++) {
        for (var x = o.dx.round() - 40; x < o.dx.round() + 40; x++) {
          total++;
          final c = px.at(x, y);
          tones.add(c);
          if (_luma(c) > 0.7) light++;
        }
      }
      expect(light / total, greaterThan(0.6));
      expect(tones.length, greaterThan(8), reason: 'grain');
      expect(_luma(at(px, v, 150, 100)), lessThan(0.3));
      expect(_luma(at(px, v, 150, 0)), greaterThan(0.5));
    });

    test('glass: dark, ink bright, with a glow around it', () async {
      final (:px, :v) = await end(VideoBoard.glass);
      expect(_luma(px.at(180, 8)), lessThan(0.2));
      expect(_luma(at(px, v, 150, 350)), greaterThan(0.9));
      final edge = v.framing.toFrame(const Vec2(150, 400));
      final near = px.at(edge.dx.round(), edge.dy.round() + 4);
      final far = px.at(edge.dx.round(), edge.dy.round() + 60);
      expect(_luma(near), greaterThan(_luma(far) + 0.04));
    });

    test('green screen: flat chroma green, strokes as they are', () async {
      final (:px, :v) = await end(VideoBoard.greenScreen);
      for (final (x, y) in [(2, 2), (357, 2), (2, 637), (357, 637), (180, 8)]) {
        expect(px.at(x, y), 0xFF00B140);
      }
      expect(_luma(at(px, v, 150, 350)), lessThan(0.05));
      expect(at(px, v, 150, 100), 0xFFFFFFFF);
    });

    test(
      'a sheet on the green screen has no paper, on the whiteboard a desk',
      () async {
        final b = TestBoard();
        b.update(b.page, {K.paperW: 300, K.paperH: 400});
        b.shape(
          ShapeNode.createProps(x: 10, y: 10, w: 280, h: 380, stroke: _black),
        );
        final green = _video(b, board: VideoBoard.greenScreen);
        final px = await _frame(green, 0);
        final centre = green.framing.toFrame(const Vec2(150, 200));
        expect(px.at(centre.dx.round(), centre.dy.round()), 0xFF00B140);
        final chalk = _video(b, board: VideoBoard.chalkboard);
        final dark = await _frame(chalk, 0);
        expect(
          _luma(dark.at(centre.dx.round(), centre.dy.round())),
          lessThan(0.3),
        );
      },
    );

    test(
      'the same frame of a chalkboard is the same bytes every time',
      () async {
        final a = _video(board(), board: VideoBoard.chalkboard);
        final b = _video(board(), board: VideoBoard.chalkboard);
        expect(
          await renderRevealFrameRgba(a, a.duration - 0.01),
          await renderRevealFrameRgba(b, b.duration - 0.01),
        );
      },
    );
  });

  group('several pages', () {
    late TestBoard b;
    late NodeId page2;

    setUp(() {
      b = TestBoard();
      b.shape(
        ShapeNode.createProps(
          x: 0,
          y: 0,
          w: 300,
          h: 300,
          fill: const SolidFill(ColorValue(0xFFE53935)),
        ),
      );
      page2 = const NodeId('page2');
      const layer2 = NodeId('layer2');
      b.doc.apply(
        Transaction([
          CreateOp(
            page2,
            NodeKind.page,
            Props(PageNode.createProps(order: b.doc.orderAtEnd(NodeId.root))),
          ),
          CreateOp(
            layer2,
            NodeKind.layer,
            Props(LayerNode.createProps(parent: page2, order: 'V')),
          ),
          CreateOp(
            const NodeId('blue'),
            NodeKind.shape,
            Props({
              ...ShapeNode.createProps(
                x: 0,
                y: 0,
                w: 300,
                h: 300,
                fill: const SolidFill(ColorValue(0xFF1E88E5)),
              ),
              K.parent: layer2.value,
              K.order: 'V',
            }),
          ),
        ]),
      );
    });

    RevealVideo movie({String? endCard}) => RevealVideo(
      scene: b.scene,
      show: planRevealShow(b.scene, [b.page, page2], duration: 20),
      width: 240,
      height: 240,
      hand: VideoHandStyle.none,
      endCard: endCard,
      text: b.measurer,
    );

    bool isRed(int c) => ((c >> 16) & 0xFF) > 180 && (c & 0xFF) < 120;
    bool isBlue(int c) => (c & 0xFF) > 180 && ((c >> 16) & 0xFF) < 120;

    test('play in order with a crossfade between them', () async {
      final v = movie();
      final first = v.show.scenes.first;
      expect(v.scenes, hasLength(2));
      expect(v.duration, 20);

      final one = await _frame(v, first.end - first.fade - 0.05);
      expect(isRed(one.at(120, 120)), isTrue);
      final mid = await _frame(v, first.end - first.fade / 2);
      final c = mid.at(120, 120);
      expect(isRed(c), isFalse);
      expect((c >> 16) & 0xFF, greaterThan(200));
      expect(c & 0xFF, inInclusiveRange(100, 200));
      final start = await _frame(v, first.end + 0.01);
      expect(start.at(120, 120), 0xFFFFFFFF);
      final two = await _frame(v, v.duration - 0.01);
      expect(isBlue(two.at(120, 120)), isTrue);
    });

    test('still frames are only those of the last page, finished', () {
      final v = movie();
      final first = v.show.scenes.first;
      expect(
        v.isStill(first.start + first.plan.drawEnd, first.end - 0.5),
        isFalse,
      );
      expect(v.isStill(v.show.drawEnd + 0.01, v.duration), isTrue);
    });

    test(
      'the closing card comes after the last page and lasts 1.2 s',
      () async {
        final v = movie(endCard: 'Made with Formea');
        expect(v.duration, closeTo(20 + videoEndCardSeconds, 1e-9));
        expect(v.frameCount(30), (21.2 * 30).round());
        final page = await _frame(v, 20);
        expect(isBlue(page.at(120, 120)), isTrue);
        final card = await _frame(v, 21);
        expect(card.at(4, 4), 0xFFFFFFFF);
        expect(card.at(120, 30), 0xFFFFFFFF);
        expect(
          card.count(0, 100, 240, 140, (c) => _luma(c) < 0.4),
          greaterThan(30),
        );
        expect(card.count(0, 0, 240, 240, isBlue), 0);
        expect(v.isStill(20.1, 20.2), isFalse);
        expect(v.isStill(20 + videoEndCardFade, 21.1), isTrue);
        expect(v.isStill(19.5, 20), isTrue);
        expect(v.isStill(19.9, 20.1), isFalse);
      },
    );
  });

  group('text being written', () {
    late TestBoard b;
    late TextSweep sweep;

    setUp(() {
      b = TestBoard();
      final id = b.shape(
        ShapeNode.createProps(
          x: 0,
          y: 0,
          w: 220,
          h: 200,
          stroke: StrokeSpec.none,
          text: RichText.plain('one two three four five six seven'),
          textStyle: const TextStyleSpec(fontSize: 30),
        ),
      );
      sweep = TextSweep(b.scene.textLayout(b.node(id) as ShapeNode)!);
    });

    test('goes line by line, left to right, in proportion to the widths', () {
      final lines = sweep.layout.result.lines;
      expect(lines.length, greaterThan(1));
      expect(sweep.at(0)!.line, same(lines.first));
      expect(sweep.at(0)!.x, 0);
      expect(sweep.at(1)!.line, same(lines.last));
      expect(sweep.at(1)!.x, closeTo(lines.last.width, 1e-9));
      var lineIndex = 0;
      var x = -1.0;
      for (var i = 0; i <= 200; i++) {
        final here = sweep.at(i / 200)!;
        final index = lines.indexOf(here.line);
        expect(index, greaterThanOrEqualTo(lineIndex));
        if (index == lineIndex) {
          expect(here.x, greaterThanOrEqualTo(x));
        }
        lineIndex = index;
        x = here.x;
      }
      expect(lineIndex, lines.length - 1);
    });

    test('shows what is behind the sweep and hides what is ahead', () {
      expect(sweep.clip(1), isNull);
      expect(sweep.clip(0)!.getBounds().isEmpty, isTrue);
      final lines = sweep.layout.result.lines;
      final o = sweep.layout.origin;
      final here = sweep.at(0.5)!;
      final clip = sweep.clip(0.5)!;
      final y = o.y + here.line.top + here.line.height / 2;
      final edge = o.x + here.line.x + here.x;
      expect(clip.contains(ui.Offset(edge - 2, y)), isTrue);
      expect(clip.contains(ui.Offset(edge + 2, y)), isFalse);
      final index = lines.indexOf(here.line);
      if (index > 0) {
        final above = lines[index - 1];
        expect(
          clip.contains(
            ui.Offset(o.x + above.x + above.width - 1, o.y + above.top + 2),
          ),
          isTrue,
        );
      }
      if (index + 1 < lines.length) {
        final below = lines[index + 1];
        expect(
          clip.contains(ui.Offset(o.x + below.x + 1, o.y + below.top + 4)),
          isFalse,
        );
      }
    });

    test('the pen is on the sweep, between the baseline and the letters', () {
      final o = sweep.layout.origin;
      for (var i = 0; i <= 100; i++) {
        final p = i / 100;
        final here = sweep.at(p)!;
        final tip = sweep.tip(p)!;
        expect(tip.x, closeTo(o.x + here.line.x + here.x, 1e-9));
        final baseline = o.y + here.line.baseline;
        expect(tip.y, lessThanOrEqualTo(baseline + 1e-9));
        expect(tip.y, greaterThanOrEqualTo(o.y + here.line.top - 1e-9));
      }
      expect(sweep.tip(0)!.y, closeTo(o.y + sweep.at(0)!.line.baseline, 1e-9));
      expect(sweep.tip(1)!.y, closeTo(o.y + sweep.at(1)!.line.baseline, 1e-9));
    });

    test('in the video, the pen is where the writing ends', () async {
      final v = _video(b, width: 480, height: 480);
      final step = v.plan.steps.single;
      final text = step.phaseOf(RevealPhaseKind.text)!;
      final glide = textGlideOf(text);
      expect(textWritten(glide / 2, glide), 0);
      expect(textWritten(1, glide), 1);
      final before = await _frame(v, text.start + text.duration * glide * 0.5);
      expect(before.count(0, 0, 480, 480, (c) => _luma(c) < 0.6), 0);
      final t = text.start + text.duration * 0.3;
      final written = textWritten(text.progressAt(t), glide);
      final here = sweep.at(written)!;
      final tip = v.framing.toFrame(v.tipAt(t)!);
      final px = await _frame(v, t);
      final o = sweep.layout.origin;
      final top = v.framing.toFrame(Vec2(0, o.y + here.line.top)).dy.round();
      final bottom = v.framing
          .toFrame(Vec2(0, o.y + here.line.top + here.line.height))
          .dy
          .round();
      bool ink(int c) => _luma(c) < 0.6;
      expect(px.count(0, top, tip.dx.round(), bottom, ink), greaterThan(10));
      expect(px.count(tip.dx.round() + 2, top, 480, bottom, ink), 0);
      expect(px.count(0, bottom + 2, 480, 480, ink), 0);
    });

    test('a shape without text has nothing to write', () {
      final id = b.shape(ShapeNode.createProps(w: 50, h: 50, stroke: _black));
      expect(b.scene.textLayout(b.node(id) as ShapeNode), isNull);
    });
  });
}
