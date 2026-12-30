import 'package:board_core/board_core.dart'
    show BoundEndpoint, K, NodeId, ShapeNode, Vec2;
import 'package:board_core/board_core.dart' as core show RichText;
import 'package:board_editor/board_editor.dart'
    show EditorController, PointerKind, messageEnd;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../design/support/preview_shoot.dart';
import 'support/preview_ink.dart';
import 'support/preview_scenes.dart';
import 'support/workspace_shot.dart';

const List<PreviewDevice> _all = [
  smallPhone,
  narrowPhone,
  phone,
  tablet,
  desktop,
];

typedef _Shot = ({
  String what,
  void Function(EditorController c, bool es) draw,
  void Function(EditorController c, PointerKind kind) act,
});

NodeId _add(
  EditorController c,
  String shape,
  String label,
  double x,
  double y, {
  double? w,
  double? h,
}) => c.insertShape(
  shape,
  center: Vec2(x, y),
  w: w,
  h: h,
  props: {K.text: core.RichText.plain(label).toJson()},
  select: false,
);

void _network(EditorController c, bool es) {
  _add(c, 'net.zone', 'VPC 10.0.0.0/16', 300, 250, w: 420, h: 360);
  final ids = [
    _add(c, 'net.loadBalancer', es ? 'Balanceador' : 'Balancer', 170, 170),
    _add(c, 'net.server', 'Web A', 300, 170),
    _add(c, 'net.server', 'Web B', 430, 170),
    _add(c, 'net.database', es ? 'Datos' : 'Data', 170, 330),
    _add(c, 'net.queue', es ? 'Cola' : 'Queue', 300, 330),
    _add(c, 'net.server', es ? 'Tareas' : 'Jobs', 430, 330),
  ];
  for (final (a, b) in [(0, 1), (1, 2), (1, 4), (4, 5)]) {
    c.insertConnector(
      BoundEndpoint(ids[a]),
      BoundEndpoint(ids[b]),
      select: false,
    );
  }
  _add(c, 'basic.roundRect', es ? 'Copia' : 'Backup', 640, 250, w: 110, h: 60);
}

void _sequence(EditorController c, bool es) {
  final names = es
      ? ['Usuario', 'Tienda', 'Pagos']
      : ['Customer', 'Shop', 'Payments'];
  final lines = [
    for (final (i, name) in names.indexed)
      _add(c, 'uml.lifeline', name, 100 + 220.0 * i, 250, w: 110, h: 420),
  ];
  final bar = c.insertShape(
    'uml.activation',
    center: const Vec2(320, 245),
    w: 14,
    h: 200,
    select: false,
  );
  void message(NodeId a, NodeId b, double y, String text, {bool back = false}) {
    final from = c.document.node(a)! as ShapeNode;
    final to = c.document.node(b)! as ShapeNode;
    c.insertConnector(
      messageEnd(c.scene, from, y, towards: to.box.center.x),
      messageEnd(c.scene, to, y, towards: from.box.center.x),
      props: {
        K.text: core.RichText.plain(text).toJson(),
        if (back) ...{K.dash: 'dashed', K.endMarker: 'arrowOpen'},
      },
      select: false,
    );
  }

  message(lines[0], bar, 160, es ? 'pide' : 'orders');
  message(bar, lines[2], 200, es ? 'cobra' : 'charges');
  message(lines[2], bar, 250, 'ok', back: true);
  message(bar, lines[0], 290, es ? 'recibo' : 'receipt', back: true);
  message(lines[0], bar, 335, es ? 'gracias' : 'thanks');
  message(lines[1], lines[0], 390, es ? 'envío' : 'shipped');
}

void _links(EditorController c, bool es) {
  void link(NodeId a, NodeId b, String text) => c.insertConnector(
    BoundEndpoint(a),
    BoundEndpoint(b),
    props: {
      K.route: 'elbow',
      if (text.isNotEmpty) K.text: core.RichText.plain(text).toJson(),
    },
    select: false,
  );
  final order = _add(c, 'basic.rect', es ? 'Pedido' : 'Order', 90, 60);
  _add(c, 'basic.rect', es ? 'Copia' : 'Backup', 260, 66);
  final send = _add(c, 'basic.rect', es ? 'Envío' : 'Shipping', 430, 60);
  link(order, send, es ? 'sale' : 'leaves');
  final cart = _add(c, 'basic.roundRect', es ? 'Carrito' : 'Cart', 90, 230);
  final pay = _add(c, 'basic.roundRect', es ? 'Pago' : 'Payment', 300, 248);
  link(cart, pay, es ? 'paga' : 'pays');
  _add(c, 'net.zone', es ? 'Banco' : 'Bank', 440, 400, w: 220, h: 170);
  final bank = _add(c, 'net.server', es ? 'Cobro' : 'Charge', 440, 410);
  final shop = _add(c, 'basic.rect', es ? 'Tienda' : 'Shop', 90, 410);
  link(shop, bank, es ? 'autoriza' : 'authorises');
}

final List<_Shot> _shots = [
  (
    what: 'tidy_links',
    draw: _links,
    act: (c, kind) =>
        c.select([c.scene.hitTest(c.pageId, const Vec2(260, 66))!.id]),
  ),
  (
    what: 'messages_moved',
    draw: _sequence,
    act: (c, kind) {
      const from = Vec2(300, 60);
      c.select([c.scene.hitTest(c.pageId, from)!.id]);
      previewDrag(c, [
        for (var i = 0; i <= 10; i++) from + Vec2(6.0 * i, 1.2 * i),
      ], kind: kind);
    },
  ),
  (
    what: 'message_drawing',
    draw: _sequence,
    act: (c, kind) {
      c.setTool('connector');
      previewDrag(
        c,
        [for (var i = 0; i <= 10; i++) Vec2(320.0 + 21.5 * i, 420 + .6 * i)],
        lift: false,
        kind: kind,
      );
    },
  ),
  (
    what: 'container_into',
    draw: _network,
    act: (c, kind) {
      final node = c.document.allNodes.last.id;
      c.select([node]);
      previewDrag(
        c,
        [for (var i = 0; i <= 10; i++) Vec2(640.0 - 30 * i, 250)],
        lift: false,
        kind: kind,
      );
    },
  ),
  (
    what: 'container_moved',
    draw: _network,
    act: (c, kind) {
      final zone = c.scene.hitTest(c.pageId, const Vec2(90, 160))?.id;
      c.select([?zone]);
      final from = kind == PointerKind.mouse
          ? const Vec2(90, 160)
          : const Vec2(235, 250);
      previewDrag(c, [
        for (var i = 0; i <= 10; i++) from + Vec2(4.0 * i, 14.0 * i),
      ], kind: kind);
    },
  ),
  (
    what: 'container_deleted',
    draw: _network,
    act: (c, kind) {
      final zone = c.scene.hitTest(c.pageId, const Vec2(90, 160))?.id;
      c
        ..select([?zone])
        ..run('edit.delete');
    },
  ),
];

void main() {
  final skip = previewDir == null;
  const themes = [(Brightness.light, 'en'), (Brightness.dark, 'es')];
  for (final (brightness, language) in themes) {
    for (final shot in _shots) {
      for (final device in _all) {
        final name = shotName(shot.what, device, brightness, language);
        testWidgets(name, skip: skip, (tester) async {
          await shootWorkspace(
            tester,
            name: name,
            scene: PreviewScene.diagram,
            device: device,
            brightness: brightness,
            language: language,
            select: false,
            prepare: (c) {
              c
                ..run('edit.selectAll')
                ..run('edit.delete');
              shot.draw(c, language == 'es');
            },
            open: (t, c) async {
              shot.act(
                c,
                device == desktop ? PointerKind.mouse : PointerKind.touch,
              );
              await t.pump();
            },
          );
        });
      }
    }
  }
}
