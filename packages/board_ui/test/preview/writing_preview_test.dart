import 'dart:math' as math;

import 'package:board_core/board_core.dart'
    show
        BoundEndpoint,
        ColorValue,
        InkBrush,
        K,
        NodeId,
        CreateOp,
        NodeKind,
        Props,
        Rect2,
        ShapeNode,
        Vec2;
import 'package:board_core/board_core.dart' as core show RichText;
import 'package:board_editor/board_editor.dart'
    show ContextMenuRequest, EditorController, PointerKind, SavedPen;
import 'package:board_ui/board_ui.dart' show ChromeButton, stickyShapeId;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../design/support/preview_shoot.dart';
import 'support/preview_ink.dart';
import 'support/preview_scenes.dart';
import 'support/workspace_shot.dart';

typedef _Shot = ({
  String what,
  PreviewScene scene,
  List<PreviewDevice> devices,
  Future<void> Function(WidgetTester tester, EditorController c) open,
});

const List<PreviewDevice> _phones = [smallPhone, narrowPhone, phone];
const List<PreviewDevice> _all = [..._phones, tablet, desktop];

Future<void> _tap(WidgetTester tester, List<String> keys) async {
  for (final k in keys) {
    await tapKey(tester, k);
  }
}

void _ownPens(EditorController c) => c.updateSettings(
  (s) => s.copyWith(
    ink: s.ink
        .saving(_pen(InkBrush.pen, '#1F2328', 3))
        .saving(_pen(InkBrush.pen, '#E5484D', 5))
        .saving(_pen(InkBrush.highlighter, '#FACC15', 22))
        .mixing(ColorValue.fromJson('#A0522D')!)
        .mixing(ColorValue.fromJson('#0E7C66')!),
  ),
);

SavedPen _pen(InkBrush brush, String color, double size) =>
    SavedPen(brush: brush, color: ColorValue.fromJson(color)!, size: size);

void _write(EditorController c) {
  for (var i = 0; i < 4; i++) {
    previewScript(c, 130 + i * 34.0, x: 60, right: 400);
  }
  c.setTool('pen', args: {'brush': 'highlighter'});
  previewDrag(c, [for (var x = 62.0; x <= 330; x += 8) Vec2(x, 158)]);
  c.setTool('pen', args: {'brush': 'pen'});
}

final Map<String, List<_Shot>> _subjects = {
  'pen': [
    (
      what: 'pen_row',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) => _tap(t, ['dock:tool.pen']),
    ),
    (
      what: 'pen_highlighter',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        c.setTool('pen', args: {'brush': 'highlighter'});
        await t.pump();
      },
    ),
    (
      what: 'pen_brushes',
      scene: PreviewScene.notebook,
      devices: _phones,
      open: (t, c) async {
        _ownPens(c);
        await _tap(t, ['dock:tool.pen', 'pen:brush']);
      },
    ),
    (
      what: 'writing_box',
      scene: PreviewScene.notebook,
      devices: _phones,
      open: (t, c) async {
        _write(c);
        c.updateSettings((s) => s.copyWith(writingBox: true));
        await t.pumpAndSettle();
        final area = t.getRect(find.byKey(const ValueKey('writing:area')));
        final g = await t.startGesture(area.centerLeft + const Offset(24, 0));
        for (var x = 24.0; x < area.width * 0.6; x += 4) {
          await g.moveTo(
            area.centerLeft + Offset(x, 22 * math.sin(x / 9) * (x % 90 / 90)),
          );
        }
        await g.up();
        await t.pumpAndSettle();
      },
    ),
    (
      what: 'pen_saved',
      scene: PreviewScene.notebook,
      devices: const [tablet, desktop],
      open: (t, c) async {
        _ownPens(c);
        await _tap(t, ['dock:tool.pen', 'pen:saved']);
      },
    ),
    (
      what: 'pen_sizes',
      scene: PreviewScene.notebook,
      devices: [..._phones, tablet],
      open: (t, c) => _tap(t, ['dock:tool.pen', 'pen:size']),
    ),
    (
      what: 'pen_colors',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _ownPens(c);
        await _tap(t, ['dock:tool.pen', 'pen:colors']);
      },
    ),
    (
      what: 'pen_mixer',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) => _tap(t, ['dock:tool.pen', 'pen:colors', 'mix:new']),
    ),
    (
      what: 'pen_mixed',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _ownPens(c);
        c.setTool('pen', args: {'brush': 'pen', 'color': '#0E7C66'});
        await t.pump();
      },
    ),
  ],
  'eraser': [
    (
      what: 'eraser_rub',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _write(c);
        await _tap(t, ['dock:tool.eraser']);
        previewDrag(c, [
          for (var i = 0; i <= 20; i++) Vec2(150 + i * 2, 110 + i * 7.0),
        ], lift: false);
        await t.pump();
      },
    ),
    (
      what: 'eraser_mode',
      scene: PreviewScene.notebook,
      devices: _phones,
      open: (t, c) async {
        _write(c);
        await _tap(t, ['dock:tool.eraser', 'eraser:mode']);
      },
    ),
  ],
  'lasso': [
    (
      what: 'lasso_loop',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _write(c);
        await _tap(t, ['dock:tool.lasso']);
        previewDrag(c, _around(const Vec2(150, 150)), lift: false);
        await t.pump();
      },
    ),
    (
      what: 'lasso_held',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _write(c);
        await _tap(t, ['dock:tool.lasso']);
        previewDrag(c, _around(const Vec2(150, 150)));
        await t.pumpAndSettle();
      },
    ),
    (
      what: 'lasso_menu',
      scene: PreviewScene.board,
      devices: _phones,
      open: (t, c) async {
        c.requests.emit(
          const ContextMenuRequest(
            screenPosition: Vec2(200, 300),
            pagePosition: Vec2(200, 300),
            target: null,
          ),
        );
        await t.pumpAndSettle();
      },
    ),
  ],
  'hold': [
    (
      what: 'hold_figures',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _dropSticky(c);
        for (final (i, figure) in _roughFigures().indexed) {
          final at = Vec2(60, 90 + i * 74.0);
          previewDrag(c, [for (final p in figure) at + p]);
          previewDrag(c, [
            for (final p in figure) at + const Vec2(170, 0) + p,
          ], rest: true);
        }
        await t.pumpAndSettle();
      },
    ),
    (
      what: 'hold_joined',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _dropSticky(c);
        final [box, oval, _, _, line] = _roughFigures();
        for (final (figure, at) in [
          (box, const Vec2(110, 90)),
          (oval, const Vec2(110, 200)),
          (box, const Vec2(110, 310)),
        ]) {
          previewDrag(c, [for (final p in figure) at + p], rest: true);
        }
        for (final y in [140.0, 250.0]) {
          previewDrag(c, [
            for (final p in line) Vec2(168 + (p.y - 27) / 3, y + p.x / 2),
          ], rest: true);
        }
        previewDrag(c, [
          for (final p in line) const Vec2(110, 365) + p,
        ], rest: true);
        c
          ..setTool('select')
          ..select([
            for (final n in c.document.allNodes)
              if (n is ShapeNode && n.shape == 'basic.ellipse') n.id,
          ])
          ..moveSelectionBy(const Vec2(70, 0));
        await t.pumpAndSettle();
      },
    ),
  ],
  'scribble': [
    for (final (what, lift) in [
      ('scribble_over', false),
      ('scribble_gone', true),
    ])
      (
        what: what,
        scene: PreviewScene.notebook,
        devices: _all,
        open: (t, c) async {
          _write(c);
          previewDrag(c, [
            for (var i = 0; i <= 14; i++)
              Vec2(54 + i * 5.5, i.isEven ? 138 : 172),
          ], lift: lift);
          await t.pumpAndSettle();
        },
      ),
  ],
  'sticky': [
    (
      what: 'sticky_new',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) => _note(t, c, 'Newton 2'),
    ),
    (
      what: 'sticky_color',
      scene: PreviewScene.board,
      devices: [..._phones, tablet],
      open: (t, c) async {
        await _note(t, c, 'Buy bread');
        c.styleSelection(const {K.fill: '#FF9EC4'}, label: 'Fill');
        await _tap(t, ['style:fill']);
      },
    ),
    (
      what: 'sticky_sizes',
      scene: PreviewScene.board,
      devices: _all,
      open: _noteSizes,
    ),
    (
      what: 'sticky_after',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        await _note(t, c, 'Newton 2');
        c
          ..commitTextEdit()
          ..styleSelection(const {K.fill: '#8FC7FF'}, label: 'Fill');
        t.view.viewInsets = FakeViewPadding.zero;
        await t.pumpAndSettle();
        await _tap(t, ['style:fill']);
      },
    ),
  ],
  'zoom': [
    (
      what: 'zoom_locked',
      scene: PreviewScene.board,
      devices: _all,
      open: (t, c) async {
        c
          ..setTool('pen')
          ..run('view.lockZoom');
        await t.pumpAndSettle();
        await t.tap(find.textContaining('%'));
        await t.pumpAndSettle();
      },
    ),
  ],
  'circuit': [
    (
      what: 'circuit_sources',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _dropSticky(c);
        NodeId part(String id, double x, double y, String name) =>
            c.insertShape(
              id,
              center: Vec2(x, y),
              props: {K.text: core.RichText.plain(name).toJson()},
            );
        final ids = [
          part('elec.dependentVoltage', 90, 120, '2 Vx'),
          part('elec.ammeter', 210, 120, 'A1'),
          part('elec.dependentCurrent', 90, 240, '3 Ix'),
          part('elec.voltmeter', 210, 240, 'V1'),
        ];
        for (final (a, b) in [(0, 1), (2, 3)]) {
          c.insertConnector(
            BoundEndpoint(ids[a]),
            BoundEndpoint(ids[b]),
            select: false,
          );
        }
        c.select(const []);
        await _tap(t, ['dock:insert.shape', 'shapes:tab:elec']);
      },
    ),
    (
      what: 'circuit_shapes',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) {
        _dropSticky(c);
        return _tap(t, ['dock:insert.shape', 'shapes:tab:elec']);
      },
    ),
    (
      what: 'circuit_two',
      scene: PreviewScene.notebook,
      devices: _all,
      open: (t, c) async {
        _dropSticky(c);
        await _tap(t, [
          'dock:insert.shape',
          'shapes:tab:elec',
          'elec.resistor',
        ]);
        previewDrag(c, [
          _arrowEast(c),
        ], kind: c.touchDensity ? PointerKind.touch : PointerKind.mouse);
        await t.pumpAndSettle();
      },
    ),
    (
      what: 'circuit_next',
      scene: PreviewScene.notebook,
      devices: _phones,
      open: (t, c) async {
        _dropSticky(c);
        await _tap(t, ['dock:insert.shape', 'shapes:tab:elec', 'elec.battery']);
        final from = _arrowEast(c);
        previewDrag(c, [
          for (var i = 0; i <= 8; i++) from + Vec2(i * 3, i * 9),
        ]);
        await t.pumpAndSettle();
      },
    ),
    (
      what: 'circuit_wire',
      scene: PreviewScene.notebook,
      devices: [..._phones, tablet],
      open: (t, c) async {
        _dropSticky(c);
        _circuit(c);
        await _tap(t, ['dock:insert.shape', 'shapes:tab:elec', 'shapes:wire']);
        previewDrag(c, [
          for (var i = 0; i <= 10; i++)
            const Vec2(420, 280).lerp(const Vec2(300, 420), i / 10),
        ], lift: false);
        await t.pump();
      },
    ),
  ],
};

List<List<Vec2>> _roughFigures() {
  List<Vec2> walk(List<Vec2> stops) => [
    for (var i = 1; i < stops.length; i++)
      for (var k = 0; k < 16; k++)
        stops[i - 1].lerp(stops[i], k / 16) +
            Vec2(1.7 * math.sin((i * 16 + k) / 5), 1.7 * math.cos(k / 4 + i)),
  ];
  return [
    walk(const [
      Vec2(2, 3),
      Vec2(118, 0),
      Vec2(120, 50),
      Vec2(1, 52),
      Vec2(0, 6),
    ]),
    [
      for (var i = 0; i <= 62; i++)
        Vec2(
          60 + 59 * math.cos(i / 10) + 1.5 * math.sin(i / 4),
          26 + 25 * math.sin(i / 10) + 1.5 * math.cos(i / 5),
        ),
    ],
    walk(const [
      Vec2(60, 0),
      Vec2(119, 27),
      Vec2(59, 53),
      Vec2(1, 25),
      Vec2(57, 1),
    ]),
    walk(const [Vec2(61, 0), Vec2(119, 52), Vec2(1, 51), Vec2(58, 2)]),
    walk(const [Vec2(0, 28), Vec2(60, 24), Vec2(120, 27)]),
  ];
}

Future<void> _note(WidgetTester t, EditorController c, String text) async {
  final touch = c.touchDensity;
  await _tap(t, ['dock:insert.sticky']);
  if (touch) t.view.viewInsets = const FakeViewPadding(bottom: 291);
  c.updateTextEdit(core.RichText.plain(text));
  await t.pumpAndSettle();
}

Future<void> _noteSizes(WidgetTester t, EditorController c) async {
  const short = 'Milk';
  const sentence = 'Ask the printer for the price of 200 posters';
  final long = List.filled(9, 'A long note keeps every word inside.').join(' ');
  NodeId? last;
  void note(String text, int column, int row, {bool old = false}) {
    final box = Rect2.fromLTWH(column * 220, row * 220, 200, 200);
    final props = c.shapeProps(
      stickyShapeId,
      box,
      extra: {
        K.text: core.RichText.plain(text).toJson(),
        if (old) K.tFitMax: null,
      },
    );
    c.apply([
      CreateOp(last = c.newId(), NodeKind.shape, Props(props)),
    ], label: 'Note');
  }

  c.select([
    for (final n in c.document.allNodes)
      if (n is ShapeNode) n.id,
  ]);
  c.run('edit.delete');
  note(long, 2, 0);
  note(short, 0, 1, old: true);
  note(long, 2, 1, old: true);
  note(sentence, 1, 1);
  note(short, 0, 0);
  c
    ..select([last!])
    ..run('view.zoomToFit');
  await t.pumpAndSettle();
  if (c.touchDensity) return;
  await _tap(t, ['topbar:inspector']);
  final inspector = find.byKey(const ValueKey('inspector:tabs'));
  await t.tapAt(t.getCenter(inspector));
  await t.pumpAndSettle();
}

void _dropSticky(EditorController c) {
  c
    ..select([
      for (final n in c.document.allNodes)
        if (n is ShapeNode && n.shape == stickyShapeId) n.id,
    ])
    ..run('edit.delete');
}

Vec2 _arrowEast(EditorController c) =>
    c.overlay.quickArrows.firstWhere((a) => a.side == 'e').position;

void _circuit(EditorController c) {
  NodeId add(String id, double x, double y, String label) => c.insertShape(
    id,
    center: Vec2(x, y),
    props: {K.text: core.RichText.plain(label).toJson()},
    select: false,
  );
  final battery = add('elec.battery', 130, 280, '9 V');
  final resistor = add('elec.resistor', 280, 160, 'R1 220 Ω');
  final led = add('elec.led', 420, 280, 'D1');
  final lamp = add('elec.lamp', 280, 420, 'L1');
  for (final (a, b) in [
    (battery, resistor),
    (resistor, led),
    (battery, lamp),
  ]) {
    c
      ..select([a, b])
      ..run('insert.connector');
  }
  c.select(const []);
}

List<Vec2> _around(Vec2 centre) => [
  for (var i = 0; i <= 46; i++)
    centre +
        Vec2(
          (100 + 8 * math.sin(i / 5)) * math.cos(i * math.pi / 24),
          (34 + 3 * math.cos(i / 4)) * math.sin(i * math.pi / 24),
        ),
];

void main() {
  final skip = previewDir == null;
  const themes = [(Brightness.light, 'en'), (Brightness.dark, 'es')];
  for (final MapEntry(key: subject, value: shots) in _subjects.entries) {
    for (final (brightness, language) in themes) {
      final names = <String>[];
      for (final shot in shots) {
        for (final device in shot.devices) {
          final name = shotName(shot.what, device, brightness, language);
          if (_phones.contains(device)) names.add(name);
          testWidgets(name, skip: skip, (tester) async {
            await shootWorkspace(
              tester,
              name: name,
              scene: shot.scene,
              device: device,
              brightness: brightness,
              language: language,
              select: false,
              phoneCorner: const ChromeButton(
                tooltip: 'feedback',
                icon: LucideIcons.messageSquareText,
              ),
              open: shot.open,
            );
          });
        }
      }
      testWidgets('contact sheet: $subject, ${brightness.name}', skip: skip, (
        tester,
      ) async {
        await writeContactSheet(
          tester,
          'writing_${subject}_${brightness.name}',
          names,
        );
      });
    }
  }
}
