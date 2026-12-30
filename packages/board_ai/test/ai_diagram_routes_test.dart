import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const _purchase = <String, Object?>{
  'nodes': [
    {'id': 'p', 'label': 'Person', 'shape': 'actor'},
    {'id': 'w', 'label': 'Formea web', 'shape': 'box'},
    {'id': 's', 'label': 'Server', 'shape': 'box'},
    {'id': 'd', 'label': 'Dodo Payments', 'shape': 'cloud'},
    {'id': 'b', 'label': 'Database', 'shape': 'cylinder'},
    {'id': 'r', 'label': 'RevenueCat', 'shape': 'box'},
  ],
  'edges': [
    {'from': 'p', 'to': 'w', 'label': 'buys'},
    {'from': 'w', 'to': 's', 'label': 'asks to pay'},
    {'from': 's', 'to': 'd', 'label': 'charge'},
    {'from': 's', 'to': 'b', 'label': 'saves'},
    {'from': 'd', 'to': 'r', 'label': 'subscription'},
    {'from': 'r', 'to': 's', 'label': 'notice'},
  ],
};

const _loop = <String, Object?>{
  'nodes': [
    {'id': 'a', 'label': 'Start', 'shape': 'round'},
    {'id': 'b', 'label': 'Review cart', 'shape': 'box'},
    {'id': 'c', 'label': 'Paid?', 'shape': 'diamond'},
    {'id': 'd', 'label': 'Orders', 'shape': 'cylinder'},
    {'id': 'u', 'label': 'Administrator', 'shape': 'actor'},
  ],
  'edges': [
    {'from': 'u', 'to': 'a'},
    {'from': 'a', 'to': 'b'},
    {'from': 'b', 'to': 'c', 'label': 'next'},
    {'from': 'c', 'to': 'd', 'label': 'yes'},
    {'from': 'c', 'to': 'a', 'label': 'no'},
  ],
};

const _skip = <String, Object?>{
  'nodes': [
    {'id': 'a', 'label': 'Order'},
    {'id': 'b', 'label': 'Charge'},
    {'id': 'c', 'label': 'Packing'},
    {'id': 'd', 'label': 'Delivery'},
  ],
  'edges': [
    {'from': 'a', 'to': 'b'},
    {'from': 'b', 'to': 'c'},
    {'from': 'c', 'to': 'd'},
    {'from': 'a', 'to': 'd', 'label': 'urgent'},
  ],
};

const _aside = <String, Object?>{
  'nodes': [
    {'id': 's', 'label': 'Student', 'shape': 'actor', 'group': 'Devices'},
    {'id': 'n', 'label': 'Notes app', 'shape': 'round', 'group': 'Devices'},
    {'id': 'i', 'label': 'Sign-in', 'shape': 'box', 'group': 'Cloud'},
    {'id': 'a', 'label': 'Accounts', 'shape': 'cylinder', 'group': 'Cloud'},
  ],
  'edges': [
    {'from': 's', 'to': 'n', 'label': 'writes'},
    {'from': 's', 'to': 'i', 'label': 'signs in'},
    {'from': 'i', 'to': 'a'},
  ],
};

const _signIn = <String, Object?>{
  'nodes': [
    {'id': 'inicio', 'label': 'Start', 'shape': 'round', 'group': 'Cliente'},
    {'id': 'usuario', 'label': 'Usuario', 'shape': 'actor', 'group': 'Cliente'},
    {
      'id': 'web',
      'label': 'App web (navegador)',
      'shape': 'rectangle',
      'group': 'Cliente',
    },
    {
      'id': 'api',
      'label': 'API del servidor',
      'shape': 'rectangle',
      'group': 'Server',
    },
    {
      'id': 'auth',
      'label': 'Servicio de autenticación',
      'shape': 'rectangle',
      'group': 'Server',
    },
    {
      'id': 'valida',
      'label': '¿Credenciales válidas?',
      'shape': 'diamond',
      'group': 'Server',
    },
    {
      'id': 'sesion',
      'label': 'Crear sesión (JWT o cookie)',
      'shape': 'rectangle',
      'group': 'Server',
    },
    {
      'id': 'rechaza',
      'label': 'Rechazar acceso (401)',
      'shape': 'rectangle',
      'group': 'Server',
    },
    {
      'id': 'negocio',
      'label': 'Lógica de negocio',
      'shape': 'rectangle',
      'group': 'Server',
    },
    {
      'id': 'db',
      'label': 'Base de datos (usuarios y datos)',
      'shape': 'cylinder',
      'group': 'Datos',
    },
    {
      'id': 'google',
      'label': 'Inicio con Google',
      'shape': 'cloud',
      'group': 'Externos',
    },
    {
      'id': 'correo',
      'label': 'Servicio de correo',
      'shape': 'cloud',
      'group': 'Externos',
    },
  ],
  'edges': [
    {'from': 'inicio', 'to': 'usuario', 'label': 'abre la app'},
    {'from': 'usuario', 'to': 'web', 'label': 'usa'},
    {'from': 'web', 'to': 'api', 'label': 'HTTPS: email y contraseña'},
    {'from': 'api', 'to': 'auth', 'label': 'login'},
    {'from': 'auth', 'to': 'db', 'label': 'busca usuario'},
    {'from': 'db', 'to': 'valida', 'label': 'devuelve hash'},
    {'from': 'valida', 'to': 'sesion', 'label': 'Sí'},
    {'from': 'valida', 'to': 'rechaza', 'label': 'No'},
    {'from': 'sesion', 'to': 'web', 'label': 'cookie de sesión'},
    {'from': 'rechaza', 'to': 'web', 'label': 'error'},
    {'from': 'api', 'to': 'negocio', 'label': 'rutas protegidas'},
    {'from': 'negocio', 'to': 'db', 'label': 'lee y escribe'},
    {'from': 'auth', 'to': 'google', 'label': 'login social (OAuth)'},
    {'from': 'auth', 'to': 'correo', 'label': 'recuperar contraseña'},
  ],
};

const _shop = <String, Object?>{
  'nodes': [
    {'id': 'cliente', 'label': 'Cliente', 'shape': 'actor', 'group': 'Cliente'},
    {
      'id': 'web',
      'label': 'Sitio web',
      'shape': 'rectangle',
      'group': 'Tienda',
    },
    {
      'id': 'carrito',
      'label': 'Carrito',
      'shape': 'rectangle',
      'group': 'Tienda',
    },
    {
      'id': 'checkout',
      'label': 'Checkout',
      'shape': 'rectangle',
      'group': 'Tienda',
    },
    {
      'id': 'inv',
      'label': '¿Hay stock?',
      'shape': 'diamond',
      'group': 'Inventario',
    },
    {
      'id': 'stock',
      'label': 'Stock de productos',
      'shape': 'cylinder',
      'group': 'Inventario',
    },
    {
      'id': 'reservar',
      'label': 'Reservar unidades',
      'shape': 'rectangle',
      'group': 'Inventario',
    },
    {
      'id': 'sinstock',
      'label': 'Cancelar pedido',
      'shape': 'rectangle',
      'group': 'Inventario',
    },
    {
      'id': 'pasarela',
      'label': 'Pasarela de pago',
      'shape': 'cloud',
      'group': 'Pagos',
    },
    {
      'id': 'pago',
      'label': '¿Pago aprobado?',
      'shape': 'diamond',
      'group': 'Pagos',
    },
    {
      'id': 'rechazo',
      'label': 'Notificar rechazo',
      'shape': 'rectangle',
      'group': 'Pagos',
    },
    {
      'id': 'pedidos',
      'label': 'Base de pedidos',
      'shape': 'cylinder',
      'group': 'Tienda',
    },
    {
      'id': 'correo',
      'label': 'Correo de confirmación',
      'shape': 'rectangle',
      'group': 'Tienda',
    },
    {
      'id': 'bodega',
      'label': 'Preparar paquete',
      'shape': 'rectangle',
      'group': 'Envíos',
    },
    {
      'id': 'guia',
      'label': 'Generar guía de envío',
      'shape': 'rectangle',
      'group': 'Envíos',
    },
    {
      'id': 'transp',
      'label': 'Transportista',
      'shape': 'cloud',
      'group': 'Envíos',
    },
    {
      'id': 'seguim',
      'label': 'Seguimiento del envío',
      'shape': 'rectangle',
      'group': 'Envíos',
    },
    {
      'id': 'entregado',
      'label': 'Pedido entregado',
      'shape': 'round',
      'group': 'Envíos',
    },
    {
      'id': 'admin',
      'label': 'Administrador',
      'shape': 'actor',
      'group': 'Operación',
    },
    {
      'id': 'reponer',
      'label': 'Reponer inventario',
      'shape': 'rectangle',
      'group': 'Operación',
    },
  ],
  'edges': [
    {'from': 'cliente', 'to': 'web', 'label': 'Navega y compra'},
    {'from': 'web', 'to': 'carrito', 'label': 'Agrega productos'},
    {'from': 'carrito', 'to': 'checkout', 'label': 'Confirma compra'},
    {'from': 'checkout', 'to': 'inv', 'label': 'Valida disponibilidad'},
    {'from': 'inv', 'to': 'reservar', 'label': 'Sí'},
    {'from': 'inv', 'to': 'sinstock', 'label': 'No'},
    {'from': 'reservar', 'to': 'stock', 'label': 'Descuenta unidades'},
    {'from': 'reservar', 'to': 'pasarela', 'label': 'Inicia cobro'},
    {'from': 'pasarela', 'to': 'pago', 'label': 'Respuesta'},
    {'from': 'pago', 'to': 'pedidos', 'label': 'Sí'},
    {'from': 'pago', 'to': 'rechazo', 'label': 'No'},
    {'from': 'rechazo', 'to': 'stock', 'label': 'Libera unidades'},
    {'from': 'rechazo', 'to': 'cliente', 'label': 'Avisa rechazo'},
    {'from': 'sinstock', 'to': 'cliente', 'label': 'Avisa sin stock'},
    {'from': 'pedidos', 'to': 'correo', 'label': 'Confirma pedido'},
    {'from': 'correo', 'to': 'cliente', 'label': 'Envía correo'},
    {'from': 'pedidos', 'to': 'bodega', 'label': 'Envía a bodega'},
    {'from': 'bodega', 'to': 'guia', 'label': 'Empaca'},
    {'from': 'guia', 'to': 'transp', 'label': 'Solicita recolección'},
    {'from': 'transp', 'to': 'seguim', 'label': 'Actualiza estado'},
    {'from': 'seguim', 'to': 'entregado', 'label': 'Entrega al cliente'},
    {'from': 'seguim', 'to': 'cliente', 'label': 'Notifica avance'},
    {'from': 'admin', 'to': 'reponer', 'label': 'Gestiona'},
    {'from': 'reponer', 'to': 'stock', 'label': 'Suma unidades'},
  ],
};

bool _segmentHits(Vec2 a, Vec2 b, Rect2 r) {
  var t0 = 0.0, t1 = 1.0;
  bool clip(double p, double q) {
    if (p == 0) return q >= 0;
    final t = q / p;
    if (p < 0) {
      if (t > t1) return false;
      if (t > t0) t0 = t;
    } else {
      if (t < t0) return false;
      if (t < t1) t1 = t;
    }
    return true;
  }

  final dx = b.x - a.x, dy = b.y - a.y;
  return clip(-dx, a.x - r.left) &&
      clip(dx, r.right - a.x) &&
      clip(-dy, a.y - r.top) &&
      clip(dy, r.bottom - a.y) &&
      t0 < t1;
}

final class _Drawn {
  _Drawn(
    Map<String, Object?> answer, [
    BoardProfile profile = BoardProfile.diagram,
  ]) : c = EditorController(
         document: Document.blank(profile: profile),
         shapes: StandardShapes.registry(),
       ) {
    ids = insertAiDiagram(c, AiDiagram.tryParse(answer)!).ids;
  }

  final EditorController c;
  late final List<NodeId> ids;

  Iterable<ShapeNode> get shapes => ids
      .map(c.document.node)
      .whereType<ShapeNode>()
      .where((s) => s.shape != 'net.zone');

  Iterable<ConnectorNode> get connectors =>
      ids.map(c.document.node).whereType<ConnectorNode>();

  ShapeNode shape(String label) =>
      shapes.firstWhere((s) => s.text.plainText == label);

  ConnectorNode edge(String from, String to) => connectors.firstWhere(
    (k) =>
        (k.from as BoundEndpoint).node == shape(from).id &&
        (k.to as BoundEndpoint).node == shape(to).id,
  );

  Rect2 textOf(ShapeNode s) {
    final t = c.scene.textLayout(s)!;
    final r = t.localContentRect;
    return Rect2.fromLTWH(
      s.box.left + r.left,
      s.box.top + r.top,
      r.width,
      r.height,
    );
  }

  bool crosses(ConnectorNode k, Rect2 r) {
    for (final line in c.scene.routeOf(k.id).path.flatten()) {
      for (var i = 1; i < line.points.length; i++) {
        if (_segmentHits(line.points[i - 1], line.points[i], r)) return true;
      }
    }
    return false;
  }
}

void main() {
  test('no word of a label is broken in two', () {
    for (final answer in [_purchase, _loop]) {
      final d = _Drawn(answer);
      for (final s in d.shapes) {
        final words = s.text.plainText.split(' ').length;
        expect(
          d.c.scene.textLayout(s)!.result.lines.length,
          lessThanOrEqualTo(words),
          reason: '"${s.text.plainText}" at ${s.box.width} wide',
        );
      }
    }
  });

  test('the arrow that leaves a figure does not run over the label under '
      'it', () {
    for (final (answer, from, to) in [
      (_purchase, 'Person', 'Formea web'),
      (_loop, 'Administrator', 'Start'),
    ]) {
      final d = _Drawn(answer);
      final label = d.textOf(d.shape(from));
      expect(label.height, greaterThan(0));
      expect(d.crosses(d.edge(from, to), label), isFalse, reason: from);
      final start = d.c.scene.routeOf(d.edge(from, to).id).start;
      expect(start.y, greaterThanOrEqualTo(label.bottom));
      expect(start.y, lessThan(label.bottom + 12));
    }
  });

  test('no arrow runs through a shape other than its two ends', () {
    for (final answer in [_purchase, _loop, _skip, _aside, _signIn, _shop]) {
      for (final profile in [BoardProfile.diagram, BoardProfile.board]) {
        final d = _Drawn(answer, profile);
        for (final k in d.connectors) {
          final ends = {
            (k.from as BoundEndpoint).node,
            (k.to as BoundEndpoint).node,
          };
          for (final s in d.shapes.where((s) => !ends.contains(s.id))) {
            expect(
              d.crosses(k, s.box.inflate(-2)),
              isFalse,
              reason:
                  '${profile.id}: ${d.c.document.node(ends.first)} … over '
                  '"${s.text.plainText}"',
            );
          }
        }
      }
    }
  });

  test('a connector label is on its own line and not over a shape', () {
    for (final answer in [_purchase, _loop, _skip, _aside]) {
      final d = _Drawn(answer);
      for (final k in d.connectors) {
        for (final label in d.c.scene.labelsOf(k.id)) {
          expect(
            d.crosses(
              k,
              label.slot == ConnectorLabelSlot.main
                  ? label.plate
                  : label.plate.inflate(ConnectorLabel.endOffset),
            ),
            isTrue,
            reason: 'on its line',
          );
          for (final s in d.shapes) {
            expect(
              label.plate.overlaps(s.box),
              isFalse,
              reason: '"${k.text.plainText}" over "${s.text.plainText}"',
            );
          }
        }
      }
    }
  });

  test('a return arrow goes around by a lane and enters from the side', () {
    final d = _Drawn(_purchase);
    final back = d.edge('RevenueCat', 'Server');
    expect(back.route, RouteKind.elbow);
    expect(back.points, hasLength(2));
    final lane = back.points.first.x;
    expect(back.points.last.x, lane, reason: 'one vertical lane');
    final all = d.shapes.map((s) => s.box).reduce((a, b) => a.union(b));
    expect(lane < all.left || lane > all.right, isTrue);
    expect(d.edge('Formea web', 'Server').points, isEmpty);
  });

  test('no line or label goes over the title of a group, and no label over '
      'another', () {
    for (final answer in [_aside, _signIn, _shop]) {
      final d = _Drawn(answer);
      final plates = [
        for (final k in d.connectors)
          for (final l in d.c.scene.labelsOf(k.id)) l.plate,
      ];
      for (final (i, a) in plates.indexed) {
        for (final b in plates.skip(i + 1)) {
          expect(a.overlaps(b), isFalse, reason: 'two labels');
        }
      }
      final zones = d.ids
          .map(d.c.document.node)
          .whereType<ShapeNode>()
          .where((s) => s.shape == 'net.zone');
      expect(zones, isNotEmpty);
      for (final z in zones) {
        final title = d.textOf(z);
        final name = z.text.plainText;
        expect(plates.any(title.overlaps), isFalse, reason: 'on "$name"');
        for (final k in d.connectors) {
          expect(d.crosses(k, title), isFalse, reason: 'through "$name"');
        }
      }
    }
  });

  test('one undo takes the whole diagram back', () {
    final d = _Drawn(_signIn);
    d.c.undo();
    expect(d.ids.map(d.c.document.node).nonNulls, isEmpty);
  });
}
