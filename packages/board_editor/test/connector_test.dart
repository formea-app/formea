import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

void main() {
  test('connector tool binds to two shapes in one undo step', () {
    final r = TestRig();
    final a = r.addShape(const Vec2(100, 100));
    final b = r.addShape(const Vec2(400, 100));
    r.c.setTool('connector');
    r.drag(const Vec2(100, 100), const Vec2(400, 100), release: false);
    expect(r.c.overlay.connectorPreview, isNotNull);
    expect(r.content, [a, b], reason: 'nothing written while dragging');
    r.up(const Vec2(400, 100));
    final id = r.c.selection.single!;
    final c = r.connector(id);
    expect(c.from, isA<BoundEndpoint>());
    expect((c.from as BoundEndpoint).node, a);
    expect((c.to as BoundEndpoint).node, b);
    expect((c.to as BoundEndpoint).anchor, const AutoAnchor());
    expect(c.endMarker, Marker.arrow);
    expect(r.c.toolId, 'select');
    expect(r.c.overlay.connectorPreview, isNull);
    r.c.undo();
    expect(r.doc.contains(id), isFalse);
  });

  test('release on empty canvas leaves a free end', () {
    final r = TestRig();
    final a = r.addShape(const Vec2(100, 100));
    r.c.setTool('connector');
    r.drag(const Vec2(100, 100), const Vec2(400, 300));
    final c = r.connector(r.c.selection.single!);
    expect((c.from as BoundEndpoint).node, a);
    expect(c.to, const FreeEndpoint(Vec2(400, 300)));
  });

  test('diagram profile binds to the nearest port', () {
    final r = TestRig(profile: BoardProfile.diagram);
    r.addShape(const Vec2(100, 100));
    final b = r.addShape(const Vec2(400, 100));
    r.c.setTool('connector');
    r.drag(const Vec2(100, 100), const Vec2(380, 100));
    final c = r.connector(r.c.selection.single!);
    final to = c.to as BoundEndpoint;
    expect(to.node, b);
    expect(to.anchor, const FixedAnchor(0, 0.5));
    expect(c.route, RouteKind.elbow);
    expect(c.corner, 4);
  });

  test('re-attach an end by dragging its handle', () {
    final r = TestRig();
    final a = r.addShape(const Vec2(100, 100));
    final b = r.addShape(const Vec2(400, 100));
    final d = r.addShape(const Vec2(400, 400));
    final id = r.c.insertConnector(
      BoundEndpoint(a, fallback: const Vec2(100, 100)),
      BoundEndpoint(b, fallback: const Vec2(400, 100)),
    );
    final end = r.handle(HandleKind.connectorEnd);
    r.drag(end.position, const Vec2(400, 400));
    expect((r.connector(id).to as BoundEndpoint).node, d);
    r.c.undo();
    expect((r.connector(id).to as BoundEndpoint).node, b);
  });

  test('a bound connector follows a moved shape; riders move waypoints', () {
    final r = TestRig();
    final a = r.addShape(const Vec2(100, 100));
    final b = r.addShape(const Vec2(400, 100));
    final id = r.c.insertConnector(
      BoundEndpoint(a, fallback: const Vec2(100, 100)),
      BoundEndpoint(b, fallback: const Vec2(400, 100)),
      props: {
        K.points: [
          [250, 50],
        ],
      },
    );
    r.c.clearSelection();
    r.drag(const Vec2(400, 100), const Vec2(400, 200));
    expect(r.shape(b).box.center, const Vec2(400, 200));
    final after = r.c.scene.endpointPosition(id, start: false);
    final onOutline = r.c.scene.outlineOf(b).nearestPoint(after).distance;
    expect(onOutline, lessThan(1e-6));
    expect(r.connector(id).points, [const Vec2(250, 50)]);
    r.c.select([a, b]);
    r.c.moveSelectionBy(const Vec2(10, 0));
    expect(r.connector(id).points, [const Vec2(260, 50)]);
  });

  test('deleting a shape frees the bound end where it was', () {
    final r = TestRig();
    final a = r.addShape(const Vec2(100, 100));
    final b = r.addShape(const Vec2(400, 100));
    final id = r.c.insertConnector(
      BoundEndpoint(a, fallback: Vec2.zero),
      BoundEndpoint(b, fallback: Vec2.zero),
    );
    final at = r.c.scene.endpointPosition(id, start: false);
    r.c.select([b]);
    r.c.deleteSelection();
    final c = r.connector(id);
    expect(c.to, isA<FreeEndpoint>());
    expect((c.to as FreeEndpoint).point, at);
    expect(c.from, isA<BoundEndpoint>());
    r.c.undo();
    expect((r.connector(id).to as BoundEndpoint).node, b);
  });

  test('segment middle handle adds a waypoint; double click removes it', () {
    final r = TestRig();
    final id = r.c.insertConnector(
      const FreeEndpoint(Vec2(100, 100)),
      const FreeEndpoint(Vec2(300, 100)),
    );
    final mid = r.handle(HandleKind.segmentMid);
    expect(mid.position, const Vec2(200, 100));
    r.drag(mid.position, const Vec2(200, 40));
    expect(r.connector(id).points, [const Vec2(200, 40)]);
    final wp = r.handle(HandleKind.waypoint, data: 0);
    r.doubleClick(wp.position);
    expect(r.connector(id).points, isEmpty);
  });

  test('quick connect click creates a connected copy', () {
    final r = TestRig(settings: quietSettings.copyWith(connectorMode: true));
    final a = r.addShape(
      const Vec2(100, 100),
      props: {K.text: RichText.plain('Hi').toJson(), K.fill: '#FF0000'},
    );
    r.c.select([a]);
    final arrows = r.c.overlay.quickArrows;
    expect(arrows.map((x) => x.side), ['n', 'e', 's', 'w']);
    final east = arrows.firstWhere((x) => x.side == 'e');
    final steps = r.c.history.undoLabel;
    r.click(east.position);
    final copy = r.c.selection.single!;
    expect(copy, isNot(a));
    final s = r.shape(copy);
    expect(s.box, Rect2.fromCenter(const Vec2(280, 100), 100, 60));
    expect(s.text.isEmpty, isTrue);
    expect(s.props[K.fill], '#FF0000');
    final conn = r.doc.connectorsAttachedTo(copy).single;
    expect((conn.from as BoundEndpoint).node, a);
    expect((conn.to as BoundEndpoint).node, copy);
    r.c.undo();
    expect(r.doc.contains(copy), isFalse);
    expect(r.doc.contains(conn.id), isFalse);
    expect(r.c.history.undoLabel, steps);
  });

  test('dragging a quick-connect arrow draws a connector from that side', () {
    final r = TestRig(settings: quietSettings.copyWith(connectorMode: true));
    final a = r.addShape(const Vec2(100, 100));
    final b = r.addShape(const Vec2(100, 400));
    r.c.select([a]);
    final south = r.c.overlay.quickArrows.firstWhere((x) => x.side == 's');
    r.drag(south.position, const Vec2(100, 400));
    final c = r.connector(r.c.selection.single!);
    expect((c.from as BoundEndpoint).node, a);
    expect((c.to as BoundEndpoint).node, b);
  });

  test('connector commands: reverse, route, clear waypoints', () {
    final r = TestRig();
    final id = r.c.insertConnector(
      const FreeEndpoint(Vec2(0, 0)),
      const FreeEndpoint(Vec2(100, 0)),
      props: {
        K.points: [
          [50, 50],
        ],
      },
    );
    r.c.run('connector.reverse');
    expect(r.connector(id).from, const FreeEndpoint(Vec2(100, 0)));
    expect(r.connector(id).startMarker, Marker.arrow);
    expect(r.connector(id).endMarker, Marker.none);
    r.c.run('connector.elbow');
    expect(r.connector(id).route, RouteKind.elbow);
    expect(r.c.commands['connector.elbow']!.isChecked!(r.c), isTrue);
    r.c.run('connector.cycleRoute');
    expect(r.connector(id).route, RouteKind.curve);
    r.c.run('connector.clearWaypoints');
    expect(r.connector(id).points, isEmpty);
  });

  test('double click a connector edits its middle label', () {
    final r = TestRig();
    final id = r.c.insertConnector(
      const FreeEndpoint(Vec2(100, 100)),
      const FreeEndpoint(Vec2(400, 100)),
    );
    r.c.clearSelection();
    r.doubleClick(const Vec2(250, 100));
    expect(r.c.textEdit?.nodeId, id);
    expect(r.c.textEdit?.slot, TextSlot.main);
    r.c.updateTextEdit(RichText.plain('yes'));
    r.c.commitTextEdit();
    expect(r.connector(id).text.plainText, 'yes');
  });

  test('a mouse sees the quick-connect arrows by default', () {
    expect(const EditorSettings().connectorMode, isTrue);
  });
}
