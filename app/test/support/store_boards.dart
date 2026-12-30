import 'dart:math' as math;

import 'package:board_app/templates/template_builder.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'handwriting.dart';
import 'store_docs.dart' show Say;

const String _yellow = '#FFE066',
    _orange = '#FFB86B',
    _pink = '#FF9EC4',
    _violet = '#C9A7FF',
    _blue = '#8FC7FF',
    _green = '#9BE39B';

const double _note = 150, _gap = 16;

Vec2 _circledNote({required bool tall}) =>
    tall ? const Vec2(30, -508) : const Vec2(170 + 2 * (_note + _gap), -260);

void buildBrainstorm(TemplateBuilder b, Say t, {required bool tall}) {
  final topic = b.shape(
    'basic.ellipse',
    -150,
    -70,
    w: 300,
    h: 140,
    text: t('Launch of our\nstudy app', 'Lanzamiento de\nnuestra app'),
    props: {
      K.fill: '#1F2328',
      K.tColor: '#FFFFFF',
      K.fontSize: 24,
      K.bold: true,
    },
  );
  final themes = [
    (
      t('Marketing', 'Marketing'),
      _orange,
      [
        t('Landing page with a demo video', 'Página con video de demo'),
        t('Post in student forums', 'Publicar en foros de estudiantes'),
        t('Campus ambassadors', 'Embajadores en el campus'),
      ],
    ),
    (
      t('Product', 'Producto'),
      _yellow,
      [
        t('Share a board by link', 'Compartir por enlace'),
        t('Dark theme', 'Tema oscuro'),
        t('Offline mode', 'Modo sin conexión'),
      ],
    ),
    (
      t('Users', 'Usuarios'),
      _green,
      [
        t('Interview 5 students', 'Entrevistar a 5 estudiantes'),
        t('Beta with 50 testers', 'Beta con 50 personas'),
        t('Onboarding in 3 steps', 'Bienvenida en 3 pasos'),
      ],
    ),
    (
      t('Risks', 'Riesgos'),
      _pink,
      [
        t('Sync conflicts', 'Conflictos al sincronizar'),
        t('App review delays', 'Demora en la revisión'),
        t('Battery use while drawing', 'Batería al dibujar'),
      ],
    ),
  ];
  final headerFills = ['#FFE3C7', '#FFF3B0', '#D8F5D8', '#FFD9E8'];
  final perRow = tall ? 2 : 3;
  final width = perRow * _note + (perRow - 1) * _gap;
  for (var i = 0; i < themes.length; i++) {
    final (name, fill, items) = themes[i];
    final left = i.isEven ? (tall ? -346.0 : -652.0) : (tall ? 30.0 : 170.0);
    final above = i < 2;
    final headerY = tall ? (above ? -176.0 : 120.0) : (above ? -94.0 : 38.0);
    final rowStep = (_note + _gap) * (above ? -1 : 1);
    final firstRow = above ? headerY - _gap - _note : headerY + 56 + _gap;
    final header = b.shape(
      'basic.roundRect',
      left,
      headerY,
      w: width,
      h: 56,
      text: name,
      props: {
        K.fill: headerFills[i],
        K.tColor: '#1F2328',
        K.fontSize: 22,
        K.bold: true,
      },
    );
    b.link(
      topic,
      header,
      props: {K.route: 'curve', K.endMarker: 'arrow', K.strokeW: 2.5},
    );
    for (var k = 0; k < items.length; k++) {
      final col = k % perRow, row = k ~/ perRow;
      b.sticky(
        left + col * (_note + _gap) + (k == 1 ? 3 : 0),
        firstRow + row * rowStep + (k.isOdd ? 6 : 0),
        size: _note,
        text: items[k],
        fill: fill,
      );
    }
  }
  if (tall) {
    b
      ..sticky(
        -346 + _note + _gap,
        120 + 56 + _gap + _note + _gap,
        size: _note,
        text: t('Ask the design team', 'Preguntar a diseño'),
        fill: _blue,
      )
      ..sticky(
        30 + _note + _gap,
        120 + 56 + _gap + _note + _gap + 4,
        size: _note,
        text: t(
          'Beta in March if sync is solid',
          'Beta en marzo si la sincronía va bien',
        ),
        fill: _violet,
      );
    return;
  }
  final pick = b.shape(
    'basic.diamond',
    -110,
    110,
    w: 220,
    h: 120,
    text: t('Beta in\nMarch?', '¿Beta en\nmarzo?'),
    props: {K.fill: '#E6F0FF', K.tColor: '#1F2328'},
  );
  b.link(topic, pick, props: {K.endMarker: 'arrow'});
  final yes = b.sticky(
    -75,
    282,
    size: _note,
    text: t('Only if sync is solid', 'Solo si la sincronía va bien'),
    fill: _violet,
  );
  b
    ..link(pick, yes, text: t('yes', 'sí'), props: {K.endMarker: 'arrow'})
    ..sticky(
      -65,
      -244,
      size: 130,
      text: t('Ask the design team', 'Preguntar a diseño'),
      fill: _blue,
    );
}

void inkBrainstorm(EditorController c, Say t, {required bool tall}) {
  final hand = Handwriting(seed: 11);
  final at = _circledNote(tall: tall);
  final cx = at.x + _note / 2, cy = at.y + _note / 2;
  final circle = [
    for (var k = 0; k <= 40; k++)
      Vec2(
        cx + 98 * math.cos(k / 40 * 6.6 - 0.4),
        cy + 92 * math.sin(k / 40 * 6.6 - 0.4),
      ),
  ];
  final text = t('must have!', 'esencial');
  final words = tall
      ? hand.line(
          text,
          x: at.x + _note + _gap + 22,
          baseline: cy + 8,
          unit: 0.8,
        )
      : hand.line(text, x: at.x - 10, baseline: at.y - 26, unit: 1.05);
  addInk(
    c,
    [hand.freehand(circle, wobble: 2), ...words.strokes],
    size: 3.2,
    color: const ColorValue(0xFFE5484D),
  );
}

void buildCloud(TemplateBuilder b, Say t) {
  const netW = 110.0, k8sW = 92.0, h = 96.0;
  final centres = <NodeId, Vec2>{};
  NodeId icon(String id, Vec2 c, double w, String text) {
    final node = b.shape(id, c.x - w / 2, c.y, w: w, h: h, text: text);
    centres[node] = c;
    return node;
  }

  NodeId net(String id, Vec2 c, String text) => icon(id, c, netW, text);
  NodeId k8s(String id, Vec2 c, String text) => icon(id, c, k8sW, text);
  NodeId zone(double x, double y, double w, double zh, String text) =>
      b.shape('net.zone', x, y, w: w, h: zh, text: text);
  Map<String, Object?> label(String s) => {K.text: RichText.plain(s).toJson()};

  const l = 75.0, m = 280.0, r = 485.0;
  zone(-20, 196, 600, 500, t('Kubernetes cluster', 'Clúster de Kubernetes'));
  zone(-20, 728, 600, 164, t('Data', 'Datos'));
  final users = net('net.users', const Vec2(l, 0), t('Customers', 'Clientes'));
  final cdn = net('net.cdn', const Vec2(m, 0), 'CDN');
  final fw = net(
    'net.firewall',
    const Vec2(r, 0),
    t('Firewall', 'Cortafuegos'),
  );
  final ingress = k8s('k8s.ingress', const Vec2(r, 250), 'Ingress');
  final svc = k8s('k8s.service', const Vec2(m, 250), t('Service', 'Servicio'));
  final cm = k8s('k8s.configMap', const Vec2(l, 250), 'ConfigMap');
  final deploy = k8s('k8s.deployment', const Vec2(m, 410), 'Deployment');
  final secret = k8s('k8s.secret', const Vec2(l, 410), 'Secret');
  final hpa = k8s('k8s.horizontalPodAutoscaler', const Vec2(r, 410), 'HPA');
  final pods = [
    for (final (i, at) in [
      const Vec2(l, 568),
      const Vec2(m, 568),
      const Vec2(r, 568),
    ].indexed)
      k8s('k8s.pod', at, 'Pod ${i + 1}'),
  ];
  final db = net(
    'net.database',
    const Vec2(l, 776),
    t('Orders DB', 'BD pedidos'),
  );
  final cache = net('net.cache', const Vec2(m, 776), t('Cache', 'Caché'));
  final queue = net('net.queue', const Vec2(r, 776), t('Queue', 'Cola'));

  const underName = FixedAnchor(0.5, 1);
  void link(NodeId from, NodeId to, Map<String, Object?> props) {
    final dy = centres[to]!.y - centres[from]!.y;
    b.controller.insertConnector(
      BoundEndpoint(from, anchor: dy > 40 ? underName : const AutoAnchor()),
      BoundEndpoint(to, anchor: dy < -40 ? underName : const AutoAnchor()),
      props: props,
      select: false,
    );
  }

  const flow = {K.endMarker: 'arrow', K.strokeW: 2.0, K.route: 'straight'};
  const config = {K.endMarker: 'arrow', K.dash: 'dashed', K.route: 'straight'};
  link(users, cdn, {...flow, ...label('HTTPS')});
  link(cdn, fw, flow);
  link(fw, ingress, flow);
  link(ingress, svc, flow);
  link(svc, deploy, flow);
  link(hpa, deploy, config);
  link(cm, deploy, config);
  link(secret, deploy, config);
  for (final pod in pods) {
    link(deploy, pod, flow);
  }
  link(pods[0], db, {...flow, ...label('SQL')});
  link(pods[1], cache, flow);
  link(pods[2], queue, flow);
}
