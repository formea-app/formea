import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notebook/notebook_rig.dart' show notebookController;
import 'support/harness.dart';
import 'support/overflow.dart';

final class _Hand {
  _Hand(this.tester, this.c);

  final WidgetTester tester;
  final EditorController c;
  int taps = 0;
  int _time = 1000;
  int _pointer = 0;

  Future<void> tap(Finder f) async {
    taps++;
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(String k) => tap(find.byKey(ValueKey(k)));

  Future<void> tapTab(String library) async {
    final tab = find.byKey(ValueKey('shapes:tab:$library'));
    await tester.ensureVisible(tab);
    await tester.pumpAndSettle();
    await tap(tab);
  }

  Vec2 arrow(String side) => c.camera.toScreen(
    c.overlay.quickArrows.firstWhere((a) => a.side == side).position,
  );

  Future<void> tapPage(Vec2 at) => dragPage(at, at);

  Future<void> dragPage(Vec2 from, Vec2 to) async {
    taps++;
    _pointer++;
    void send(PointerPhase phase, Vec2 p) => c.pointer(
      PointerInput(
        pointer: _pointer,
        phase: phase,
        position: p,
        kind: PointerKind.touch,
        timeMs: _time += 16,
      ),
    );
    send(PointerPhase.down, from);
    if (from != to) {
      for (var i = 1; i <= 6; i++) {
        send(PointerPhase.move, from.lerp(to, i / 6));
      }
    }
    send(PointerPhase.up, to);
    await tester.pumpAndSettle();
  }
}

Future<_Hand> _open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  BoardDensity density = BoardDensity.touch,
}) async {
  setSurface(tester, size);
  final c = notebookController();
  addTearDown(c.dispose);
  c.viewportSize = Vec2(size.width, size.height);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        canvas: const FakeCanvas(),
        initialDensity: density,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Hand(tester, c);
}

List<ShapeNode> _symbols(EditorController c) => [
  for (final n in c.document.allNodes)
    if (n is ShapeNode && n.shape.startsWith('elec.')) n,
];

void _expectOneWire(EditorController c) {
  final wire = c.document.allNodes.whereType<ConnectorNode>().single;
  expect(wire.route, RouteKind.elbow);
  expect(wire.startMarker, Marker.none);
  expect(wire.endMarker, Marker.none);
  expect({
    (wire.from as BoundEndpoint).node,
    (wire.to as BoundEndpoint).node,
  }, _symbols(c).map((n) => n.id).toSet());
}

void main() {
  for (final size in const [
    Size(320, 640),
    Size(360, 740),
    Size(390, 844),
    Size(820, 1180),
  ]) {
    testWidgets('two connected resistors in at most five taps, '
        '${size.width.toInt()} px', (tester) async {
      final hand = await _open(tester, size: size);
      await hand.tapKey('dock:insert.shape');
      await hand.tapTab('elec');
      await hand.tapKey('elec.resistor');
      final at = hand.arrow('e');
      expect(at.x, inInclusiveRange(0, size.width), reason: 'on the screen');
      await hand.tapPage(at);
      expect(_symbols(hand.c), hasLength(2));
      _expectOneWire(hand.c);
      expect(hand.taps, lessThanOrEqualTo(5));
    });
  }

  testWidgets('two different symbols in five: the picker beside a symbol '
      'offers its library', (tester) async {
    final hand = await _open(tester);
    await hand.tapKey('dock:insert.shape');
    await hand.tapTab('elec');
    await hand.tapKey('elec.battery');
    final at = hand.arrow('e');
    await hand.dragPage(at, at + const Vec2(90, 40));
    final offered = tester
        .widgetList<ShapeTile>(
          find.descendant(
            of: find.byType(QuickInsertPicker),
            matching: find.byType(ShapeTile),
          ),
        )
        .map((t) => t.def.library);
    expect(offered, hasLength(8));
    expect(offered.toSet(), {'elec'});
    await hand.tapKey('quick:elec.resistor');
    expect(_symbols(hand.c).map((n) => n.shape), [
      'elec.battery',
      'elec.resistor',
    ]);
    _expectOneWire(hand.c);
    expect(hand.taps, 5);
  });

  testWidgets('the picker elsewhere offers the shapes of the profile', (
    tester,
  ) async {
    final hand = await _open(tester);
    hand.c.insertShape('elec.resistor');
    final ids = frequentShapeIds(hand.c);
    expect(ids.first, 'elec.resistor');
    expect(ids.skip(1), everyElement(startsWith('basic.')));
  });

  testWidgets('the shapes open where the last symbol came from', (
    tester,
  ) async {
    final hand = await _open(tester);
    await hand.tapKey('dock:insert.shape');
    expect(find.byKey(const ValueKey('basic.rect')), findsOneWidget);
    await hand.tapTab('elec');
    await hand.tapKey('elec.resistor');
    await hand.tapKey('dock:insert.shape');
    expect(find.byKey(const ValueKey('elec.resistor')), findsOneWidget);
    expect(find.byKey(const ValueKey('basic.rect')), findsNothing);
  });

  testWidgets('on a phone the libraries share one line, and the open one is '
      'in view', (tester) async {
    final hand = await _open(tester, size: const Size(320, 640));
    Rect tab(String id) =>
        tester.getRect(find.byKey(ValueKey('shapes:tab:$id')));
    await hand.tapKey('dock:insert.shape');
    final card = tester.getRect(find.byType(ShapesPopover));
    expect({
      for (final id in ['basic', 'elec', 'logic', 'note']) tab(id).top,
    }, hasLength(1));
    await tester.drag(
      find.byKey(const ValueKey('shapes:tab:basic')),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    await hand.tapTab('note');
    await hand.tapKey('note.sticky');
    await hand.tapKey('dock:insert.shape');
    expect(tab('note').left, greaterThanOrEqualTo(card.left));
    expect(tab('note').right, lessThanOrEqualTo(card.right));
  });

  testWidgets('with a mouse every tab of the shapes is in view', (
    tester,
  ) async {
    final hand = await _open(
      tester,
      size: const Size(1280, 800),
      density: BoardDensity.mouse,
    );
    await hand.tapKey('dock:insert.shape');
    final card = tester.getRect(find.byType(ShapesPopover));
    for (final id in ['basic', 'elec', 'logic', 'note']) {
      final tab = tester.getRect(find.byKey(ValueKey('shapes:tab:$id')));
      expect(tab.left, greaterThanOrEqualTo(card.left), reason: id);
      expect(tab.right, lessThanOrEqualTo(card.right), reason: id);
    }
  });

  for (final size in const [Size(320, 640), Size(390, 844)]) {
    testWidgets('the symbols carry their names under a finger, in whole rows, '
        '${size.width.toInt()} px', (tester) async {
      final hand = await _open(tester, size: size);
      await hand.tapKey('dock:insert.shape');
      await hand.tapTab('elec');
      final grid = tester.getRect(
        find.descendant(
          of: find.byType(ShapesPopover),
          matching: find.byType(GridView),
        ),
      );
      final tiles = find.descendant(
        of: find.byType(ShapesPopover),
        matching: find.byType(ShapeTile),
      );
      expect(tester.widgetList<ShapeTile>(tiles).first.showName, isTrue);
      var rows = <double>{};
      for (final tile in tiles.hitTestable().evaluate()) {
        final r = tester.getRect(find.byWidget(tile.widget));
        rows = {...rows, r.top};
        expect(r.bottom, lessThanOrEqualTo(grid.bottom + 1));
      }
      expect(rows.length, greaterThanOrEqualTo(2));
      expect(
        find.descendant(of: tiles, matching: find.text('Resistor')),
        findsWidgets,
      );
    });
  }

  testWidgets('the wire is named beside the symbols, and only there', (
    tester,
  ) async {
    final hand = await _open(tester);
    final dock = find.byKey(const ValueKey('dock:insert.shape'));
    await hand.tap(dock);
    expect(find.byKey(const ValueKey('shapes:wire')), findsNothing);
    await hand.tapTab('elec');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('shapes:wire')),
        matching: find.text('Wire'),
      ),
      findsOneWidget,
    );
    await hand.tapKey('shapes:wire');
    expect(find.byType(ShapesPopover), findsNothing);
    expect(hand.c.commands['tool.wire']!.isChecked!(hand.c), isTrue);
    expect(
      tester.widget<ChromeButton>(dock).selected,
      isTrue,
      reason: 'the button it came from shows it is armed',
    );
    await hand.tap(dock);
    await hand.tapTab('logic');
    expect(find.byKey(const ValueKey('shapes:wire')), findsOneWidget);
  });

  for (final locale in BoardL10n.supportedLocales) {
    testWidgets('the popover fits a 320 px phone, $locale', (tester) async {
      setSurface(tester, const Size(320, 640));
      final c = notebookController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        hostCentered(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 304),
            child: ShapesPopover(controller: c),
          ),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final tab = find.byKey(const ValueKey('shapes:tab:elec'));
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('shapes:wire')), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(overflowingFlexes(tester), isEmpty);
    });
  }
}
