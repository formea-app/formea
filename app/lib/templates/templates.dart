library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';

import '../l10n/generated/app_l10n.dart';
import 'template_builder.dart';

final class DocumentTemplate {
  const DocumentTemplate({
    required this.id,
    required this.profile,
    required this.label,
    required this.build,
    this.paper,
  });

  final String id;

  final BoardProfile profile;

  final String? paper;

  final String Function(AppL10n l) label;

  final void Function(TemplateBuilder b, AppL10n l) build;

  void buildInto(EditorController c, AppL10n l) {
    final b = TemplateBuilder(c);
    build(b, l);
    b.finish();
    c.openingHeight = c.scene.boundsOfAll([
      for (final layer in c.document.childrenOf(c.pageId))
        for (final n in c.document.childrenOf(layer.id)) n.id,
    ])?.bottom;
  }
}

final List<DocumentTemplate> documentTemplates = List.unmodifiable([
  DocumentTemplate(
    id: 'classDiagram',
    profile: BoardProfile.diagram,
    label: (l) => l.tplClassDiagram,
    build: _classDiagram,
  ),
  DocumentTemplate(
    id: 'sequence',
    profile: BoardProfile.diagram,
    label: (l) => l.tplSequence,
    build: _sequence,
  ),
  DocumentTemplate(
    id: 'flowchart',
    profile: BoardProfile.diagram,
    label: (l) => l.tplFlowchart,
    build: _flowchart,
  ),
  DocumentTemplate(
    id: 'clientServer',
    profile: BoardProfile.diagram,
    label: (l) => l.tplClientServer,
    build: _clientServer,
  ),
  DocumentTemplate(
    id: 'erModel',
    profile: BoardProfile.diagram,
    label: (l) => l.tplErModel,
    build: _erModel,
  ),
  DocumentTemplate(
    id: 'network',
    profile: BoardProfile.diagram,
    label: (l) => l.tplNetwork,
    build: _network,
  ),
  DocumentTemplate(
    id: 'circuit',
    profile: BoardProfile.notebook,
    paper: 'grid.small',
    label: (l) => l.tplCircuit,
    build: (b, l) => voltageDivider(b, x: 120, y: 142, scale: 1.6),
  ),
  DocumentTemplate(
    id: 'brainstorm',
    profile: BoardProfile.board,
    label: (l) => l.tplBrainstorm,
    build: _brainstorm,
  ),
  DocumentTemplate(
    id: 'kanban',
    profile: BoardProfile.board,
    label: (l) => l.tplKanban,
    build: _kanban,
  ),
  DocumentTemplate(
    id: 'retrospective',
    profile: BoardProfile.board,
    label: (l) => l.tplRetrospective,
    build: _retrospective,
  ),
]);

const Map<String, Object?> _inherits = {
  K.endMarker: 'triangleOpen',
  K.route: 'elbow',
};

void _classDiagram(TemplateBuilder b, AppL10n l) {
  String cls(String name, String body) => '$name\n---\n$body';
  final base = b.shape(
    'uml.class',
    260,
    60,
    w: 200,
    h: 120,
    text: cls(l.tplClassEntity, l.tplClassEntityBody),
  );
  final user = b.shape(
    'uml.class',
    80,
    300,
    w: 200,
    h: 130,
    text: cls(l.tplClassUser, l.tplClassUserBody),
  );
  final order = b.shape(
    'uml.class',
    440,
    300,
    w: 200,
    h: 130,
    text: cls(l.tplClassOrder, l.tplClassOrderBody),
  );
  b
    ..link(user, base, props: _inherits)
    ..link(order, base, props: _inherits)
    ..link(
      user,
      order,
      text: l.tplClassPlaces,
      props: {K.endMarker: 'arrowOpen'},
    );
}

void _sequence(TemplateBuilder b, AppL10n l) {
  final names = [l.tplSeqUser, l.tplSeqApp, l.tplSeqServer];
  final lines = [
    for (final (i, name) in names.indexed)
      b.shape('uml.lifeline', 80 + 220.0 * i, 60, w: 120, h: 360, text: name),
  ];
  b
    ..message(lines[0], lines[1], 160, text: l.tplSeqRequest)
    ..message(lines[1], lines[2], 220, text: l.tplSeqQuery)
    ..message(lines[2], lines[1], 280, text: l.tplSeqResult, answer: true)
    ..message(lines[1], lines[0], 340, text: l.tplSeqResponse, answer: true);
}

void _flowchart(TemplateBuilder b, AppL10n l) {
  final start = b.shape(
    'flow.terminator',
    220,
    40,
    w: 160,
    h: 56,
    text: l.tplFlowStart,
  );
  final step = b.shape(
    'flow.process',
    210,
    150,
    w: 180,
    h: 64,
    text: l.tplFlowStep,
  );
  final ok = b.shape(
    'flow.decision',
    220,
    270,
    w: 160,
    h: 100,
    text: l.tplFlowCheck,
  );
  final fix = b.shape(
    'flow.process',
    460,
    288,
    w: 160,
    h: 64,
    text: l.tplFlowFix,
  );
  final end = b.shape(
    'flow.terminator',
    220,
    430,
    w: 160,
    h: 56,
    text: l.tplFlowEnd,
  );
  b
    ..link(start, step)
    ..link(step, ok)
    ..link(ok, end, text: l.tplYes)
    ..link(ok, fix, text: l.tplNo)
    ..link(fix, step);
}

void _clientServer(TemplateBuilder b, AppL10n l) {
  final client = b.shape(
    'net.browser',
    60,
    180,
    w: 120,
    h: 90,
    text: l.tplCsClient,
  );
  final lb = b.shape(
    'net.loadBalancer',
    260,
    180,
    w: 120,
    h: 90,
    text: l.tplCsBalancer,
  );
  final s1 = b.shape('net.server', 460, 80, w: 120, h: 90, text: l.tplCsServer);
  final s2 = b.shape(
    'net.server',
    460,
    280,
    w: 120,
    h: 90,
    text: l.tplCsServer,
  );
  final cache = b.shape(
    'net.cache',
    680,
    20,
    w: 120,
    h: 90,
    text: l.tplCsCache,
  );
  final db = b.shape(
    'net.database',
    680,
    180,
    w: 120,
    h: 90,
    text: l.tplCsDatabase,
  );
  b
    ..link(client, lb, text: 'HTTPS')
    ..link(lb, s1)
    ..link(lb, s2)
    ..link(s1, cache)
    ..link(s1, db)
    ..link(s2, db);
}

void _erModel(TemplateBuilder b, AppL10n l) {
  final customer = b.shape(
    'er.entity',
    60,
    100,
    w: 200,
    h: 130,
    text: '${l.tplErCustomer}\n---\n${l.tplErCustomerBody}',
  );
  final order = b.shape(
    'er.entity',
    480,
    100,
    w: 200,
    h: 130,
    text: '${l.tplErOrder}\n---\n${l.tplErOrderBody}',
  );
  b.link(
    customer,
    order,
    text: l.tplErPlaces,
    props: {K.startMarker: 'crowOne', K.endMarker: 'crowZeroOrMany'},
  );
}

void _network(TemplateBuilder b, AppL10n l) {
  final internet = b.shape(
    'net.internet',
    60,
    180,
    w: 120,
    h: 90,
    text: l.tplNetInternet,
  );
  final fw = b.shape(
    'net.firewall',
    240,
    180,
    w: 110,
    h: 90,
    text: l.tplNetFirewall,
  );
  final router = b.shape(
    'net.router',
    410,
    180,
    w: 110,
    h: 90,
    text: l.tplNetRouter,
  );
  final sw = b.shape(
    'net.switch',
    580,
    180,
    w: 110,
    h: 90,
    text: l.tplNetSwitch,
  );
  final server = b.shape(
    'net.server',
    760,
    80,
    w: 110,
    h: 90,
    text: l.tplNetServer,
  );
  final laptop = b.shape(
    'net.laptop',
    760,
    280,
    w: 110,
    h: 90,
    text: l.tplNetLaptop,
  );
  b
    ..link(internet, fw)
    ..link(fw, router)
    ..link(router, sw)
    ..link(sw, server)
    ..link(sw, laptop);
}

NodeId voltageDivider(
  TemplateBuilder b, {
  double x = 160,
  double y = 80,
  double scale = 1.5,
}) {
  final step = 130 * scale, row = 90 * scale;
  NodeId part(String id, double dx, double dy, String lead, [String? text]) =>
      b.symbol(id, x + dx, y + dy, lead: lead, text: text, scale: scale);
  final battery = part('elec.battery', 0, 0, 'plus', '9 V');
  final ammeter = part('elec.ammeter', step, 0, 'a', '3 mA');
  final r1 = part('elec.resistor', 0, row, 'a', 'R1 = 1 kΩ');
  final r2 = part('elec.resistor', step, row, 'a', 'R2 = 2 kΩ');
  final voltmeter = part('elec.voltmeter', step, 1.9 * row, 'a', '6 V');
  final ground = part('elec.ground', 1.85 * step, 1.4 * row, 'n');
  b
    ..wire(battery, 'plus', r1, 'a')
    ..wire(battery, 'minus', ammeter, 'a')
    ..wire(ammeter, 'b', r2, 'b')
    ..wire(r1, 'b', r2, 'a')
    ..wire(voltmeter, 'a', r2, 'a')
    ..wire(voltmeter, 'b', r2, 'b')
    ..wire(r2, 'b', ground, 'n');
  return voltmeter;
}

void _brainstorm(TemplateBuilder b, AppL10n l) {
  final center = b.shape(
    'basic.ellipse',
    300,
    240,
    w: 220,
    h: 120,
    text: l.tplBrainTopic,
  );
  const colors = [
    '#FFE066',
    '#FFB86B',
    '#FF9EC4',
    '#C9A7FF',
    '#8FC7FF',
    '#9BE39B',
  ];
  for (var i = 0; i < 6; i++) {
    final a = -math.pi / 2 + i * math.pi / 3;
    final x = 410 + 300 * math.cos(a) - 70;
    final y = 300 + 230 * math.sin(a) - 70;
    final note = b.sticky(
      x,
      y,
      size: 140,
      text: l.tplBrainIdea(i + 1),
      fill: colors[i],
    );
    b.link(center, note, props: {K.endMarker: 'none'});
  }
}

void _columns(
  TemplateBuilder b,
  List<String> headings,
  List<String> fills,
  String Function(int n) note,
  List<int> counts,
) {
  var n = 0;
  for (var c = 0; c < headings.length; c++) {
    final x = 60.0 + c * 260;
    b.shape(
      'basic.roundRect',
      x,
      40,
      w: 230,
      h: 56,
      text: headings[c],
      props: {
        K.fill: '#E3E3E0',
        K.stroke: 'none',
        K.tColor: '#1F2328',
        K.bold: true,
        K.fontSize: 22,
      },
    );
    for (var r = 0; r < counts[c]; r++) {
      b.sticky(
        x + 25,
        120 + r * 200,
        size: 180,
        text: note(++n),
        fill: fills[c],
      );
    }
  }
}

void _kanban(TemplateBuilder b, AppL10n l) => _columns(
  b,
  [l.tplKanbanTodo, l.tplKanbanDoing, l.tplKanbanDone],
  const ['#FFE066', '#8FC7FF', '#9BE39B'],
  l.tplKanbanTask,
  const [2, 1, 1],
);

void _retrospective(TemplateBuilder b, AppL10n l) => _columns(
  b,
  [l.tplRetroWell, l.tplRetroImprove, l.tplRetroActions],
  const ['#9BE39B', '#FFB86B', '#8FC7FF'],
  (_) => l.tplRetroNote,
  const [1, 1, 1],
);

Document illustrationFor(BoardProfile profile) {
  final c = EditorController(
    document: Document.blank(profile: profile),
    shapes: StandardShapes.registry(),
  );
  final b = TemplateBuilder(c);
  switch (profile) {
    case BoardProfile.board:
      final a = b.sticky(0, 0, size: 120, fill: '#FFE066');
      final m = b.sticky(170, 40, size: 120, fill: '#FF9EC4');
      b.sticky(60, 150, size: 120, fill: '#8FC7FF');
      b.link(a, m);
    case BoardProfile.diagram:
      final p = b.shape('flow.process', 0, 20, w: 120, h: 60);
      final d = b.shape('flow.decision', 170, 0, w: 120, h: 100);
      final db = b.shape('flow.database', 190, 150, w: 80, h: 80);
      final s = b.shape('flow.terminator', 10, 160, w: 100, h: 50);
      b
        ..link(p, d)
        ..link(d, db)
        ..link(p, s);
    case BoardProfile.sketch:
      final wave = [
        for (var i = 0; i <= 40; i++)
          Vec2(i * 7.0, 60 + 30 * math.sin(i / 40 * 2 * math.pi)),
      ];
      final loop = [
        for (var i = 0; i <= 48; i++)
          Vec2(
            140 + 70 * math.cos(i / 48 * 2 * math.pi),
            170 + 40 * math.sin(i / 48 * 2 * math.pi),
          ),
      ];
      b
        ..ink(wave, size: 4)
        ..ink(loop, size: 3, color: '#2F6FED');
    case BoardProfile.notebook:
      for (var row = 0; row < 3; row++) {
        b.ink([
          for (var i = 0; i <= 36; i++)
            Vec2(i * 7.0, 70 + row * 46 + 7 * math.sin(i * 0.9 + row)),
        ], size: 3);
      }
      b
        ..ink(
          [
            for (var i = 0; i <= 20; i++)
              Vec2(i * 7.0, 16 + 8 * math.sin(i * 0.8)),
          ],
          size: 5,
          color: '#2F6FED',
        )
        ..ink(
          [const Vec2(0, 36), const Vec2(150, 36)],
          size: 2,
          color: '#2F6FED',
        );
  }
  b.finish();
  final doc = Document.fromNodes(c.document.toNodeList());
  c.dispose();
  return doc;
}
