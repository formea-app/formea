library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

TestRig _rig([EraserChoice eraser = const EraserChoice()]) {
  final r = TestRig(settings: quietSettings.copyWith(eraser: eraser));
  r.c.setTool('pen', args: {'brush': 'pen', 'size': 2});
  return r;
}

NodeId _draw(TestRig r, Vec2 a, Vec2 b, {String brush = 'pen'}) {
  r.c.setTool('pen', args: {'brush': brush});
  r.down(a);
  for (var i = 1; i <= 10; i++) {
    r.move(a.lerp(b, i / 10));
  }
  r.up(b);
  return r.content.last;
}

List<InkNode> _ink(TestRig r) => [
  for (final id in r.content)
    if (r.doc.node(id) case final InkNode n) n,
];

List<Vec2> _points(InkNode n) => [
  for (final s in inkNodeLocalSamples(n)) n.toPage.apply(Vec2(s.x, s.y)),
];

void main() {
  test('rubbing the middle of a stroke leaves both ends', () {
    final r = _rig();
    final id = _draw(r, const Vec2(100, 100), const Vec2(300, 100));
    r.c.setTool('eraser');
    r.drag(const Vec2(180, 60), const Vec2(180, 140));
    final pieces = _ink(r);
    expect(pieces, hasLength(2));
    final xs = [
      for (final n in pieces) _points(n).map((p) => p.x).toList()..sort(),
    ]..sort((a, b) => a.first.compareTo(b.first));
    expect(xs.first.first, closeTo(100, 0.05));
    expect(xs.first.last, closeTo(167, 0.6));
    expect(xs.last.first, closeTo(193, 0.6));
    expect(xs.last.last, closeTo(300, 0.05));
    final kept = r.doc.node(id)! as InkNode;
    expect(_points(kept).map((p) => p.x).reduce(math.max), closeTo(300, 0.05));
    expect(pieces.map((n) => n.size), everyElement(2));
    expect(pieces.first.id, id);
  });

  test('one rub is one undo step, whatever it cut, and it redoes', () {
    final r = _rig();
    _draw(r, const Vec2(100, 100), const Vec2(300, 100));
    _draw(r, const Vec2(100, 150), const Vec2(300, 150));
    _draw(r, const Vec2(100, 200), const Vec2(110, 200));
    final before = _ink(r).map((n) => n.props.toJson()).toList();
    r.c.setTool('eraser');
    r.down(const Vec2(200, 80));
    for (final p in const [
      Vec2(200, 160),
      Vec2(100, 200),
      Vec2(112, 200),
      Vec2(250, 160),
      Vec2(250, 90),
      Vec2(195, 90),
    ]) {
      r.move(p);
    }
    r.up(const Vec2(195, 90));
    final after = _ink(r).map((n) => n.props.toJson()).toList();
    expect(after, isNot(before));
    r.c.undo();
    expect(_ink(r).map((n) => n.props.toJson()).toList(), before);
    r.c.redo();
    expect(_ink(r).map((n) => n.props.toJson()).toList(), after);
    r.c.undo();
    r.c.undo();
    expect(_ink(r), hasLength(2), reason: 'the rub was one step');
  });

  test('a cancelled rub leaves everything as it was', () {
    final r = _rig();
    _draw(r, const Vec2(100, 100), const Vec2(300, 100));
    final before = _ink(r).single.props.toJson();
    r.c.setTool('eraser');
    r.down(const Vec2(200, 80));
    r.move(const Vec2(200, 120));
    expect(_ink(r), hasLength(2));
    r.cancel(const Vec2(200, 120));
    expect(_ink(r).single.props.toJson(), before);
    expect(r.c.overlay.penTip, isNull);
  });

  test('a rub that only shortens a stroke still ends in a final change', () {
    final r = _rig();
    _draw(r, const Vec2(100, 100), const Vec2(300, 100));
    r.c.setTool('eraser');
    var settled = 0;
    r.doc.changes.listen((ch) {
      if (!ch.transaction.interim) settled++;
    });
    r.down(const Vec2(300, 100));
    r.move(const Vec2(280, 100));
    r.up(const Vec2(280, 100));
    expect(settled, 1);
    expect(_points(_ink(r).single).last.x, closeTo(267, 0.6));
    r.c.undo();
    expect(_points(_ink(r).single).last.x, closeTo(300, 0.05));
  });

  test('the whole-stroke eraser removes every stroke it touches', () {
    final r = _rig(const EraserChoice(wholeStrokes: true));
    _draw(r, const Vec2(100, 100), const Vec2(100, 300));
    _draw(r, const Vec2(200, 100), const Vec2(200, 300));
    _draw(r, const Vec2(400, 100), const Vec2(400, 300));
    r.c.setTool('eraser');
    r.drag(const Vec2(50, 150), const Vec2(250, 150));
    expect(_ink(r), hasLength(1));
    r.c.undo();
    expect(_ink(r), hasLength(3));
  });

  for (final whole in [false, true]) {
    test('highlighter only leaves the writing (whole strokes: $whole)', () {
      final r = _rig(EraserChoice(wholeStrokes: whole, highlighterOnly: true));
      final word = _draw(r, const Vec2(100, 100), const Vec2(300, 100));
      final written = r.doc.node(word)!.props.toJson();
      _draw(
        r,
        const Vec2(100, 100),
        const Vec2(300, 100),
        brush: 'highlighter',
      );
      r.c.setTool('eraser');
      r.drag(const Vec2(200, 60), const Vec2(200, 140));
      expect(r.doc.node(word)!.props.toJson(), written);
      final marks = _ink(r).where((n) => n.brush == InkBrush.highlighter);
      expect(marks, hasLength(whole ? 0 : 2));
    });
  }

  test('locked strokes and other nodes are untouched', () {
    final r = _rig();
    final id = _draw(r, const Vec2(100, 100), const Vec2(300, 100));
    final shape = r.addShape(const Vec2(200, 100));
    r.c.select([id]);
    r.c.run('arrange.lock');
    expect(r.doc.isLocked(id), isTrue);
    final before = r.doc.node(id)!.props.toJson();
    r.c.setTool('eraser');
    r.drag(const Vec2(200, 60), const Vec2(200, 140));
    expect(r.doc.node(id)!.props.toJson(), before);
    expect(r.doc.contains(shape), isTrue);
    expect(r.content, hasLength(2));
  });

  test('it clears the same width on screen at every zoom', () {
    for (final size in EraserSize.values) {
      final r = _rig(EraserChoice(size: size));
      _draw(r, const Vec2(0, 100), const Vec2(400, 100));
      r.c.camera = const Camera(origin: Vec2(150, 50), zoom: 4);
      r.c.setTool('eraser');
      r.drag(const Vec2(200, 100), const Vec2(200, 300));
      final [a, b] = _ink(r);
      final ends = [
        for (final n in [a, b]) ..._points(n).map((p) => p.x),
      ];
      final left = ends.where((x) => x < 200).reduce(math.max);
      final right = ends.where((x) => x > 200).reduce(math.min);
      final gap = (right - left) * 4;
      expect(gap, inInclusiveRange(size.diameterPx + 3, size.diameterPx + 9));
    }
  });

  test('the pieces keep the pressure and the pace of the stroke', () {
    final r = _rig();
    r.c.setTool('pen');
    r.down(
      const Vec2(100, 100),
      kind: PointerKind.stylus,
      pressure: 0.2,
      hasPressure: true,
    );
    for (var i = 1; i <= 20; i++) {
      r.move(
        Vec2(100 + i * 10, 100),
        kind: PointerKind.stylus,
        pressure: 0.2 + i / 40,
        hasPressure: true,
      );
    }
    r.up(const Vec2(300, 100), kind: PointerKind.stylus);
    r.drag(const Vec2(200, 60), const Vec2(200, 140), kind: PointerKind.eraser);
    expect(r.c.toolId, 'pen', reason: 'the eraser end of the pen');
    for (final n in _ink(r)) {
      final at = _points(n);
      for (final (i, s) in n.samples.indexed) {
        expect(s.pressure, closeTo(0.2 + (at[i].x - 100) / 400, 0.004));
        if (i == 0) continue;
        final pace =
            (s.timeMs! - n.samples[i - 1].timeMs!) / (at[i].x - at[i - 1].x);
        expect(pace, closeTo(1.6, 0.6));
      }
    }
  });

  test('pieces keep what a newer version wrote on the stroke', () {
    final r = _rig();
    final id = _draw(r, const Vec2(100, 100), const Vec2(300, 100));
    r.c.apply([
      UpdateOp(id, const {'glow': 'soft', K.name: 'Axis'}),
    ], label: 'x');
    r.c.setTool('eraser');
    r.drag(const Vec2(200, 60), const Vec2(200, 140));
    for (final n in _ink(r)) {
      expect(n.props['glow'], 'soft');
      expect(n.name, 'Axis');
    }
  });

  test('the ring shows what it clears, hovering and rubbing', () {
    final r = _rig(const EraserChoice(size: EraserSize.large));
    r.c.setTool('eraser');
    r.hover(const Vec2(40, 40));
    expect(r.c.overlay.penTip!.radius, 26);
    expect(r.c.overlay.penTip!.color, isNull);
    r.down(const Vec2(50, 50));
    r.move(const Vec2(70, 50));
    expect(r.c.overlay.penTip!.center, const Vec2(70, 50));
    r.up(const Vec2(70, 50));
    r.c.endHover();
    expect(r.c.overlay.penTip, isNull);
  });

  test('a choice survives its JSON form; nonsense reads as the default', () {
    const mine = EraserChoice(
      size: EraserSize.large,
      wholeStrokes: true,
      highlighterOnly: true,
    );
    expect(EraserChoice.fromJson(mine.toJson()), mine);
    for (final bad in [
      null,
      'x',
      <String, Object?>{'size': 'huge', 'whole': 'yes', 'highlighter': 1},
    ]) {
      expect(EraserChoice.fromJson(bad), const EraserChoice());
    }
  });
}
