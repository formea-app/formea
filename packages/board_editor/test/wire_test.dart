library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

const _resistor = 'elec.resistor';

NodeId _symbol(TestRig r, Vec2 center, {String id = _resistor}) =>
    r.c.insertShape(id, center: center, select: false);

Vec2 _terminal(TestRig r, NodeId id, int index) {
  final p = terminalsOf(r.c, r.shape(id))[index];
  return r.c.scene.anchorPosition(id, p.u, p.v);
}

ConnectorNode _onlyConnector(TestRig r) =>
    r.doc.allNodes.whereType<ConnectorNode>().single;

void _expectWire(ConnectorNode n) {
  expect(n.route, RouteKind.elbow);
  expect(n.startMarker, Marker.none);
  expect(n.endMarker, Marker.none);
  expect(n.corner, 0);
}

void _expectOn(TestRig r, Endpoint e, NodeId id, int index) {
  final p = terminalsOf(r.c, r.shape(id))[index];
  expect(e, isA<BoundEndpoint>());
  final b = e as BoundEndpoint;
  expect(b.node, id);
  final at = b.anchor as FixedAnchor;
  expect(at.u, closeTo(p.u, 1e-3));
  expect(at.v, closeTo(p.v, 1e-3));
}

void main() {
  for (final profile in [BoardProfile.notebook, BoardProfile.board]) {
    test('the quick arrow of a symbol adds the next one, wired '
        '(${profile.name})', () {
      final r = TestRig(profile: profile);
      final a = _symbol(r, const Vec2(300, 300));
      final b = r.c.quickConnect(a, 'e')!;
      final wire = _onlyConnector(r);
      _expectWire(wire);
      _expectOn(r, wire.from, a, 1);
      _expectOn(r, wire.to, b, 0);
      expect(
        _terminal(r, a, 1).y,
        closeTo(_terminal(r, b, 0).y, 1e-9),
        reason: 'the two leads are in line',
      );
      r.c.undo();
      expect(r.content, [a], reason: 'the symbol and its wire are one step');
    });
  }

  test('a drag from a symbol to a symbol is a wire between terminals', () {
    final r = TestRig(profile: BoardProfile.notebook);
    final a = _symbol(r, const Vec2(200, 300));
    final b = _symbol(r, const Vec2(500, 400));
    r.c.setTool('connector');
    r.drag(
      r.c.scene.boundsOf(a).center + const Vec2(4, -4),
      r.c.scene.boundsOf(b).center - const Vec2(6, 4),
    );
    final wire = _onlyConnector(r);
    _expectWire(wire);
    _expectOn(r, wire.from, a, 1);
    _expectOn(r, wire.to, b, 0);
  });

  test('an arrow between a note and a symbol keeps pointing', () {
    final r = TestRig(profile: BoardProfile.notebook);
    final note = r.addShape(const Vec2(200, 200));
    final a = _symbol(r, const Vec2(500, 200));
    r.c.setTool('connector');
    r.drag(const Vec2(200, 200), r.c.scene.boundsOf(a).center);
    expect(_onlyConnector(r).endMarker, Marker.arrow);
    r.c.undo();
    r.c.setTool('connector');
    r.drag(r.c.scene.boundsOf(a).center, const Vec2(200, 200));
    final back = _onlyConnector(r);
    expect((back.to as BoundEndpoint).node, note);
    expect(back.endMarker, Marker.arrow, reason: 'it reaches no symbol');
  });

  test('what the person asked for wins over the wire', () {
    final r = TestRig(profile: BoardProfile.notebook);
    final a = _symbol(r, const Vec2(200, 300));
    final b = _symbol(r, const Vec2(500, 300));
    r.c.run('insert.arrow');
    r.drag(r.c.scene.boundsOf(a).center, r.c.scene.boundsOf(b).center);
    expect(_onlyConnector(r).endMarker, Marker.arrow);
  });

  test('ordinary shapes are joined as before', () {
    final r = TestRig(profile: BoardProfile.notebook);
    final a = r.addShape(const Vec2(200, 200));
    r.c.quickConnect(a, 'e');
    final n = _onlyConnector(r);
    expect(n.route, RouteKind.straight);
    expect(n.endMarker, Marker.arrow);
    expect((n.from as BoundEndpoint).anchor, const AutoAnchor());
  });

  test('two selected symbols are joined by the terminals facing', () {
    final r = TestRig(profile: BoardProfile.notebook);
    final a = _symbol(r, const Vec2(500, 300));
    final b = _symbol(r, const Vec2(200, 300));
    r.c
      ..select([a, b])
      ..run('insert.connector');
    final wire = _onlyConnector(r);
    _expectWire(wire);
    final ends = [wire.from, wire.to].cast<BoundEndpoint>();
    final left = ends.firstWhere((e) => e.node == b);
    final right = ends.firstWhere((e) => e.node == a);
    _expectOn(r, left, b, 1);
    _expectOn(r, right, a, 0);
  });

  group('the wire tool', () {
    test('draws wires one after another, from anywhere', () {
      final r = TestRig(profile: BoardProfile.notebook);
      final a = _symbol(r, const Vec2(200, 300));
      final b = _symbol(r, const Vec2(500, 300));
      final box = r.addShape(const Vec2(500, 500));
      r.c.run('tool.wire');
      expect(r.c.commands['tool.wire']!.isChecked!(r.c), isTrue);
      r.drag(_terminal(r, a, 1), _terminal(r, b, 0));
      _expectWire(_onlyConnector(r));
      expect(r.c.toolId, 'connector', reason: 'it stays armed');
      r.drag(const Vec2(500, 500), _terminal(r, b, 1));
      final second = r.doc.allNodes.whereType<ConnectorNode>().last;
      _expectWire(second);
      expect((second.from as BoundEndpoint).node, box);
      _expectOn(r, second.to, b, 1);
    });

    test('W arms it and the connector tool is not it', () {
      final r = TestRig(profile: BoardProfile.notebook);
      r.key('w');
      expect(r.c.commands['tool.wire']!.isChecked!(r.c), isTrue);
      r.c.setTool('connector');
      expect(r.c.commands['tool.wire']!.isChecked!(r.c), isFalse);
    });

    test('its first symbol may be missing: a wire from the empty page', () {
      final r = TestRig(profile: BoardProfile.notebook);
      final b = _symbol(r, const Vec2(500, 300));
      r.c.run('tool.wire');
      r.drag(
        const Vec2(200, 300),
        r.c.scene.boundsOf(b).center - const Vec2(5, 0),
      );
      final wire = _onlyConnector(r);
      _expectWire(wire);
      expect(wire.from, isA<FreeEndpoint>());
      _expectOn(r, wire.to, b, 0);
    });
  });

  test('an end of a wire dragged onto a symbol takes a terminal', () {
    final r = TestRig(profile: BoardProfile.notebook);
    final a = _symbol(r, const Vec2(200, 300));
    final b = _symbol(r, const Vec2(500, 300));
    final c = _symbol(r, const Vec2(500, 500));
    r.c
      ..select([a, b])
      ..run('insert.connector');
    final wire = _onlyConnector(r);
    r.c
      ..setTool('select')
      ..select([wire.id]);
    r.drag(
      r.handle(HandleKind.connectorEnd).position,
      r.c.scene.boundsOf(c).center - const Vec2(5, 0),
    );
    _expectOn(r, _onlyConnector(r).to, c, 0);
  });

  test('without the wire tool the chosen shape decides', () {
    final r = TestRig(profile: BoardProfile.notebook);
    final a = _symbol(r, const Vec2(300, 300));
    void letGo() {
      r.c.setTool('connector');
      r.drag(_terminal(r, a, 1), const Vec2(560, 300), kind: PointerKind.touch);
    }

    letGo();
    r.c.completeQuickInsert('elec.lamp');
    _expectWire(_onlyConnector(r));
    r.c.undo();
    letGo();
    r.c.completeQuickInsert('note.sticky');
    expect(_onlyConnector(r).endMarker, Marker.arrow);
  });

  test('a finger that lets go on the page: the next symbol comes wired', () {
    final r = TestRig(profile: BoardProfile.board);
    final a = _symbol(r, const Vec2(300, 300));
    r.c.run('tool.wire');
    r.drag(_terminal(r, a, 1), const Vec2(560, 300), kind: PointerKind.touch);
    final request = r.requests.whereType<QuickInsertRequest>().single;
    expect((request.from! as BoundEndpoint).node, a);
    final b = r.c.completeQuickInsert('elec.capacitor')!;
    final wire = _onlyConnector(r);
    _expectWire(wire);
    _expectOn(r, wire.from, a, 1);
    _expectOn(r, wire.to, b, 0);
    r.c.undo();
    expect(r.content, [a]);
  });
}
