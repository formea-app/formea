library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

const _resistor = 'elec.resistor';

TestRig _sheetOn(Vec2 view, {PointerKind kind = PointerKind.touch}) {
  final r = TestRig(
    document: notebookDocument(
      size: const Vec2(595.28, 841.89),
      ids: SequentialIdGenerator(),
    ),
  );
  r.c
    ..assumePointerKind(kind)
    ..viewportSize = view
    ..stripInsets = const StripInsets(top: 90, bottom: 110);
  r.c.showPage(r.c.pageId, fit: true);
  return r;
}

Rect2 _onScreen(TestRig r, NodeId id) {
  final b = r.c.scene.boundsOf(id);
  return Rect2.fromPoints([
    r.c.camera.toScreen(b.topLeft),
    r.c.camera.toScreen(b.bottomRight),
  ]);
}

double _labelPx(TestRig r, NodeId id) =>
    r.shape(id).textStyle.fontSize * r.c.camera.zoom;

Rect2 _arrowBox(TestRig r, QuickConnectArrow a) => Rect2.fromCenter(
  r.c.camera.toScreen(a.position),
  touchHandleHitPx,
  touchHandleHitPx,
);

void main() {
  for (final view in const [Vec2(320, 640), Vec2(360, 740), Vec2(390, 844)]) {
    group('a phone ${view.x.toInt()} px wide', () {
      test('a new symbol is long enough for two fingers and its name can be '
          'read; on paper it is the size it always is', () {
        final r = _sheetOn(view);
        final reading = r.c.camera.zoom;
        expect(reading, lessThan(0.7), reason: 'the sheet fits the width');
        final id = r.c.insertShape(_resistor);
        final box = _onScreen(r, id);
        expect(box.width, greaterThanOrEqualTo(80));
        expect(_labelPx(r, id), closeTo(textEditZoomPx, 1e-6));
        final def = r.c.shapes.resolve(_resistor);
        expect(r.shape(id).w, def.defaultWidth);
        expect(r.shape(id).h, def.defaultHeight);
        expect(box.left, greaterThanOrEqualTo(0));
        expect(box.right, lessThanOrEqualTo(view.x));
        expect(box.top, greaterThanOrEqualTo(90));
        expect(box.bottom, lessThanOrEqualTo(view.y - 110));
      });

      test('its copy, one tap away, is in view with the arrow that goes on '
          'and what it is joined to', () {
        final r = _sheetOn(view);
        final a = r.c.insertShape(_resistor);
        final b = r.c.quickConnect(a, 'e')!;
        final box = _onScreen(r, b);
        expect(box.left, greaterThanOrEqualTo(0));
        final next = r.c.overlay.quickArrows.firstWhere((q) => q.side == 'e');
        expect(_arrowBox(r, next).right, lessThanOrEqualTo(view.x));
        final first = _onScreen(r, a);
        expect(first.right, greaterThan(30));
        if (view.x >= 390) expect(first.left, greaterThanOrEqualTo(0));
      });

      test('the next one of the library lands in line with it, in view', () {
        final r = _sheetOn(view);
        final a = r.c.insertShape(_resistor);
        final b = r.c.insertShape('elec.lamp');
        expect(
          r.c.scene.frameOf(b).left - r.c.scene.frameOf(a).right,
          closeTo(besideGap, 1),
        );
        final box = _onScreen(r, b);
        expect(box.left, greaterThanOrEqualTo(0));
        expect(box.right, lessThanOrEqualTo(view.x));
        expect(_onScreen(r, a).right, greaterThan(30));
      });

      test('no arrow lies on the symbol beside', () {
        final r = _sheetOn(view);
        final a = r.c.insertShape(_resistor);
        final b = r.c.quickConnect(a, 'e')!;
        void clear() {
          final other = _onScreen(r, a);
          for (final arrow in r.c.overlay.quickArrows) {
            expect(
              _arrowBox(r, arrow).overlaps(other),
              isFalse,
              reason: '${arrow.side} at zoom ${r.c.camera.zoom}',
            );
          }
        }

        expect(r.c.selection.ids, [b]);
        clear();
        for (final zoom in [0.25, 0.4, 0.6, 0.8, 1.0, 2.0, 4.0]) {
          r.c.zoomTo(zoom);
          clear();
        }
      });
    });
  }

  test('symbol after symbol, the scale of the circuit stays', () {
    final r = _sheetOn(const Vec2(390, 844));
    r.c.insertShape(_resistor);
    final zoom = r.c.camera.zoom;
    for (final id in ['elec.ground', 'elec.lamp', 'elec.battery']) {
      r.c.insertShape(id);
      expect(r.c.camera.zoom, zoom, reason: id);
    }
  });

  test('naming the new symbol does not move the page again', () {
    final r = _sheetOn(const Vec2(390, 844));
    final id = r.c.insertShape(_resistor);
    final zoom = r.c.camera.zoom;
    r.c.beginTextEdit(id);
    expect(r.c.camera.zoom, zoom);
  });

  test('a row of symbols ends at the edge of the sheet, not outside', () {
    final r = _sheetOn(const Vec2(390, 844));
    final sheet = r.c.paperRect!;
    for (var i = 0; i < 9; i++) {
      final id = r.c.insertShape(_resistor);
      expect(sheet.containsRect(r.c.scene.frameOf(id)), isTrue, reason: '$i');
    }
    final boxes = [
      for (final n in r.c.document.allNodes)
        if (n is ShapeNode) r.c.scene.frameOf(n.id),
    ];
    for (var i = 0; i < boxes.length; i++) {
      for (var j = i + 1; j < boxes.length; j++) {
        expect(boxes[i].overlaps(boxes[j]), isFalse, reason: '$i on $j');
      }
    }
  });

  test('the person\'s own zoom stays when the name can be read at it', () {
    for (final view in const [Vec2(820, 1180), Vec2(390, 844)]) {
      final r = _sheetOn(view);
      if (view.x < 800) r.c.zoomTo(1.1);
      final zoom = r.c.camera.zoom;
      r.c.insertShape(_resistor);
      expect(r.c.camera.zoom, zoom, reason: '$view');
    }
  });

  test('a mouse, and a shape that is not a symbol, leave the view alone', () {
    final mouse = _sheetOn(const Vec2(390, 844), kind: PointerKind.mouse);
    final before = mouse.c.camera;
    mouse.c.insertShape(_resistor);
    expect(mouse.c.camera, before);

    final touch = _sheetOn(const Vec2(390, 844));
    final open = touch.c.camera;
    touch.c.insertShape('basic.rect');
    expect(touch.c.camera, open);
  });

  test('one undo takes the symbol; the view stays where the hand is', () {
    final r = _sheetOn(const Vec2(390, 844));
    r.c.insertShape(_resistor);
    final view = r.c.camera;
    r.c.undo();
    expect(r.c.document.allNodes.whereType<ShapeNode>(), isEmpty);
    expect(r.c.camera, view);
  });

  group('arrows by touch', () {
    late TestRig r;
    setUp(() => r = TestRig()..c.assumePointerKind(PointerKind.touch));
    Set<String> sides() => {for (final a in r.c.overlay.quickArrows) a.side};

    test('an arrow whose circle only touches the neighbour is left out', () {
      final a = r.addShape(const Vec2(300, 300), w: 120, h: 60);
      r.addShape(const Vec2(465, 300), w: 60, h: 60);
      r.c.select([a]);
      expect(sides(), {'n', 's', 'w'});
    });

    test('a hollow shape is as much in the way as a filled one', () {
      final a = r.addShape(const Vec2(300, 300), w: 120, h: 60);
      final b = r.addShape(const Vec2(430, 300), w: 100, h: 100);
      r.c
        ..select([b])
        ..styleSelection(const {K.fill: null});
      r.c.select([a]);
      expect(sides(), isNot(contains('e')));
    });

    test('the zone around a shape is not in its way, nor a locked one', () {
      final zone = r.addShape(const Vec2(300, 300), w: 600, h: 500);
      final a = r.addShape(const Vec2(300, 300), w: 120, h: 60);
      r.c.select([a]);
      expect(sides(), hasLength(4));
      final b = r.addShape(const Vec2(430, 300), w: 100, h: 100);
      r.c
        ..select([b])
        ..run('arrange.lock');
      r.c.select([a]);
      expect(sides(), hasLength(4), reason: '$zone and $b are not in the way');
    });
  });
}
