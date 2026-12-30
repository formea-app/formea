import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    hide kPrimaryButton, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Future<EditorController> _pump(
  WidgetTester tester,
  Size size, {
  BoardDensity density = BoardDensity.touch,
  InkMemory ink = const InkMemory(),
  bool pen = true,
}) async {
  setSurface(tester, size);
  final c = makeController(profile: BoardProfile.notebook)
    ..updateSettings((s) => s.copyWith(ink: ink));
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        canvas: const FakeCanvas(),
        initialDensity: density,
      ),
    ),
  );
  c.setTool(pen ? 'pen' : 'select');
  await tester.pumpAndSettle();
  return c;
}

void _arm(EditorController c, InkBrush brush, String color, double size) =>
    c.setTool(
      'pen',
      args: {
        ToolArgs.brush: brush.id,
        ToolArgs.color: color,
        ToolArgs.size: size,
      },
    );

Future<void> _open(WidgetTester tester, String key) async {
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Color _swatch(WidgetTester tester, Finder within) => Color(
  (tester
              .widget<SwatchDot>(
                find.descendant(of: within, matching: find.byType(SwatchDot)),
              )
              .value
          as SwatchColor)
      .color
      .argb,
);

void main() {
  for (final (name, size, density, menu) in [
    ('phone', const Size(320, 640), BoardDensity.touch, 'pen:brush'),
    ('tablet', const Size(820, 1180), BoardDensity.touch, 'pen:saved'),
    ('desktop', const Size(1280, 800), BoardDensity.mouse, 'pen:saved'),
  ]) {
    testWidgets('$name: three pens are set aside, taken with one tap each and '
        'let go', (tester) async {
      final c = await _pump(tester, size, density: density);
      final pens = [
        (InkBrush.pen, '#E5484D', 3.0),
        (InkBrush.highlighter, '#FACC15', 22.0),
        (InkBrush.pencil, '#0091FF', 8.0),
      ];
      for (final (brush, color, width) in pens) {
        _arm(c, brush, color, width);
        await tester.pumpAndSettle();
        await _open(tester, menu);
        await _open(tester, 'pen:save');
        expect(_key('pen:save'), findsNothing);
        await tester.tapAt(const Offset(4, 300));
        await tester.pumpAndSettle();
      }
      expect(c.settings.ink.saved, hasLength(3));

      _arm(c, InkBrush.marker, '#30A46C', 12);
      await tester.pumpAndSettle();
      await _open(tester, menu);
      expect(tester.widget<MenuRow>(_key('pen:save')).onTap, isNull);
      expect(find.text(l10nOf('en').savedPensFullLabel), findsOneWidget);
      expect(find.text('Highlighter 22'), findsOneWidget);

      await _open(tester, 'pen:saved:1');
      expect(find.byType(MenuRow), findsNothing);
      expect(c.toolArgs, {
        ToolArgs.brush: 'highlighter',
        ToolArgs.color: '#FACC15',
        ToolArgs.size: 22,
      });

      await _open(tester, menu);
      await tester.tap(_key('pen:forget').first);
      await tester.pumpAndSettle();
      expect(c.settings.ink.saved.map((p) => p.brush), [
        InkBrush.highlighter,
        InkBrush.pencil,
      ]);
      expect(_key('pen:saved:2'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every control of the menu is a whole target under a finger', (
    tester,
  ) async {
    await _pump(
      tester,
      const Size(320, 640),
      ink: const InkMemory(
        saved: [SavedPen(brush: InkBrush.pen, color: ColorValue.ink, size: 5)],
      ),
    );
    await _open(tester, 'pen:brush');
    for (final f in [
      _key('pen:saved:0'),
      _key('pen:forget'),
      _key('pen:save'),
    ]) {
      final box = tester.getSize(f);
      expect(box.height, greaterThanOrEqualTo(44));
      expect(box.width, greaterThanOrEqualTo(44));
    }
    expect(find.bySemanticsLabel('Pen 5, Colour #1F2328'), findsOneWidget);
  });

  testWidgets('a phone on its side reaches the end of the menu', (
    tester,
  ) async {
    final c = await _pump(
      tester,
      const Size(568, 320),
      ink: const InkMemory(
        saved: [
          SavedPen(brush: InkBrush.pen, color: ColorValue.ink, size: 5),
          SavedPen(brush: InkBrush.pen, color: ColorValue.ink, size: 8),
          SavedPen(brush: InkBrush.pen, color: ColorValue.ink, size: 12),
        ],
      ),
    );
    await _open(tester, 'pen:brush');
    await tester.ensureVisible(_key('pen:fingerDraws'));
    await tester.pumpAndSettle();
    await _open(tester, 'pen:fingerDraws');
    expect(c.settings.fingerDraws, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, density) in [
    ('phone', const Size(320, 640), BoardDensity.touch),
    ('phone on its side', const Size(568, 320), BoardDensity.touch),
    ('tablet', const Size(820, 1180), BoardDensity.touch),
    ('desktop', const Size(1280, 800), BoardDensity.mouse),
  ]) {
    testWidgets('$name: a colour is mixed, written with and kept', (
      tester,
    ) async {
      final c = await _pump(tester, size, density: density);
      await _open(tester, 'pen:colors');
      await _open(tester, 'mix:new');
      final field = tester.getRect(_key('mix:shade'));
      final hue = tester.getRect(_key('mix:hue'));
      final window = Offset.zero & size;
      for (final box in [field, hue, tester.getRect(_key('mix:use'))]) {
        expect(window.contains(box.topLeft), isTrue);
        expect(window.contains(box.bottomRight), isTrue);
      }
      final before = c.toolArgs[ToolArgs.color];
      await tester.tapAt(hue.centerLeft + Offset(hue.width / 3, 0));
      await tester.dragFrom(field.center, Offset(field.width, -field.height));
      await tester.pump();
      expect(c.toolArgs[ToolArgs.color], before);
      await _open(tester, 'mix:use');
      expect(find.byType(ColorMixer), findsNothing);
      expect(find.byType(InkColorPanel), findsNothing);
      final color = ColorValue.fromJson(c.toolArgs[ToolArgs.color])!;
      expect(color.green, 255);
      expect(color.red, lessThan(6));
      expect(color.blue, lessThan(6));
      expect(c.settings.ink.mixed, [color]);

      if (_key('pen:saved').evaluate().isNotEmpty) {
        expect(
          tester.widget<ChromeButton>(_key('pen:colors')).selected,
          isTrue,
        );
        expect(_swatch(tester, _key('pen:colors')).toARGB32(), color.argb);
      } else {
        expect(_key('pen:color:${color.toHex()}'), findsOneWidget);
      }
      await tester.tap(_key('pen:color:#E5484D'));
      await tester.pumpAndSettle();
      await _open(tester, 'pen:colors');
      await _open(tester, 'mixed:${color.toHex()}');
      expect(c.toolArgs[ToolArgs.color], color.toHex());
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('with a keyboard a colour is written by its code or found with '
      'the arrows', (tester) async {
    final c = await _pump(
      tester,
      const Size(1280, 800),
      density: BoardDensity.mouse,
    );
    await _open(tester, 'pen:colors');
    await _open(tester, 'mix:new');
    await tester.enterText(_key('mix:code'), '12ab9f');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(c.toolArgs[ToolArgs.color], '#12AB9F');

    await _open(tester, 'pen:colors');
    await _open(tester, 'mix:new');
    Focus.of(
      tester.element(
        find.descendant(
          of: _key('mix:shade'),
          matching: find.byType(RawGestureDetector),
        ),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await _open(tester, 'mix:use');
    final darker = ColorValue.fromJson(c.toolArgs[ToolArgs.color])!;
    expect(darker.green, lessThan(0xAB));
    expect(darker.green, greaterThan(darker.blue));
    expect(c.settings.ink.mixed.map((c) => c.toHex()), [
      darker.toHex(),
      '#12AB9F',
    ]);
  });

  testWidgets('a code that is a colour of the palette is that colour, not a '
      'mixed one', (tester) async {
    final c = await _pump(
      tester,
      const Size(1280, 800),
      density: BoardDensity.mouse,
    );
    await _open(tester, 'pen:colors');
    await _open(tester, 'mix:new');
    await tester.enterText(_key('mix:code'), '#E5484D');
    await _open(tester, 'mix:use');
    expect(c.toolArgs[ToolArgs.color], '#E5484D');
    expect(c.settings.ink.mixed, isEmpty);
  });

  testWidgets('drawings already made take a mixed colour too', (tester) async {
    final c = await _pump(
      tester,
      const Size(1280, 800),
      density: BoardDensity.mouse,
      pen: false,
    );
    const id = NodeId('ink');
    final ops = <Op>[];
    final layer = c.ensureLayer(ops);
    c.apply([
      ...ops,
      CreateOp(
        id,
        NodeKind.ink,
        Props(
          InkNode.createProps(
            parent: layer,
            order: 'V',
            x: 100,
            y: 100,
            w: 100,
            h: 40,
            samples: const [InkSample(0, 0), InkSample(100, 40)],
          ),
        ),
      ),
    ]);
    c.select([id]);
    await tester.pumpAndSettle();
    final l = l10nOf('en');
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is ChromeButton && w.tooltip == l.inkColorLabel,
      ),
    );
    await tester.pumpAndSettle();
    await _open(tester, 'mix:new');
    await _open(tester, 'mix:use');
    final mixed = c.settings.ink.mixed.single;
    expect((c.document.node(id)! as InkNode).color, mixed);
    expect(
      tester.widget<ChromeButton>(_key('mixed:${mixed.toHex()}')).selected,
      isTrue,
    );
  });

  group('the stylus asks for its colours', () {
    testWidgets('they open over the dock, and close when it asks again', (
      tester,
    ) async {
      for (final size in const [Size(390, 844), Size(1024, 1366)]) {
        final c = await _pump(tester, size, pen: false);
        c.stylusAction(StylusAction.palette);
        await tester.pumpAndSettle();
        expect(c.toolId, 'pen');
        expect(find.byType(InkColorPanel), findsOneWidget);
        c.stylusAction(StylusAction.palette);
        await tester.pumpAndSettle();
        expect(find.byType(InkColorPanel), findsNothing);
        c.stylusAction(StylusAction.palette);
        await tester.pumpAndSettle();
        expect(find.byType(InkColorPanel), findsOneWidget);
        await tester.tapAt(const Offset(4, 400));
        await tester.pumpAndSettle();
        expect(find.byType(InkColorPanel), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('not over another card', (tester) async {
      final c = await _pump(tester, const Size(1024, 1366));
      await _open(tester, 'pen:saved');
      c.stylusAction(StylusAction.palette);
      await tester.pumpAndSettle();
      expect(find.byType(InkColorPanel), findsNothing);
      expect(find.byType(MenuRow), findsWidgets);
    });
  });
}
