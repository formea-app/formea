import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

double _luminance(Color c) => c.computeLuminance();

double _contrast(Color a, Color b) {
  final hi = _luminance(a) > _luminance(b) ? a : b;
  final lo = identical(hi, a) ? b : a;
  return (_luminance(hi) + 0.05) / (_luminance(lo) + 0.05);
}

void main() {
  test('layout breakpoints', () {
    expect(BoardLayout.of(360), BoardLayout.compact);
    expect(BoardLayout.of(699), BoardLayout.compact);
    expect(BoardLayout.of(700), BoardLayout.medium);
    expect(BoardLayout.of(1099), BoardLayout.medium);
    expect(BoardLayout.of(1100), BoardLayout.wide);
  });

  test('text reads on the chrome in both themes', () {
    for (final t in [BoardTheme.light, BoardTheme.dark]) {
      final muted = Color.alphaBlend(t.textMuted, t.chrome);
      expect(_contrast(t.text, t.chrome), greaterThan(7), reason: '$t');
      expect(_contrast(muted, t.chrome), greaterThan(3));
      expect(_contrast(t.onAccent, t.accent), greaterThan(3));
      if (t.brightness == Brightness.light) {
        expect(_contrast(t.onAccent, t.accent), greaterThan(4.5));
      }
      expect(_contrast(t.accent, t.chrome), greaterThan(3));
      expect(_contrast(t.danger, t.chrome), greaterThan(3));
    }
  });

  test('the tokens hold their values', () {
    for (final t in [BoardTheme.light, BoardTheme.dark]) {
      expect(t.glassTint.a, closeTo(0.72, 0.01), reason: '$t');
      expect(t.scrim.r + t.scrim.g + t.scrim.b, 0);
      expect(t.fill.a, lessThan(t.fillStrong.a));
      expect(t.textFaint.a, lessThan(t.textMuted.a));
      expect(t.floatingShadow, isNotEmpty);
    }
    expect(BoardTheme.light.raised, BoardTheme.light.chrome);
    expect(BoardTheme.dark.raised, isNot(BoardTheme.dark.chrome));
    expect(BoardTheme.dark.chromeAlt, const Color(0xFF000000));
  });

  test('type, radii and metrics follow the density', () {
    expect(BoardType.touch.body.fontSize, 17);
    expect(BoardType.mouse.body.fontSize, 13);
    expect(BoardType.touch.largeTitle.fontSize, 34);
    expect(BoardType.touch.largeTitle.fontWeight, FontWeight.w700);
    expect(BoardType.touch.headline.fontWeight, FontWeight.w600);
    expect(BoardType.touch.body.letterSpacing, lessThan(0));
    expect(BoardType.touch.subhead.letterSpacing ?? 0, 0);
    expect(BoardType.touch.body.fontFamily, contains('Inter'));
    expect(BoardRadii.touch.field, 12);
    expect(BoardRadii.mouse.field, 8);
    expect(BoardRadii.sheet, 32);
    expect(BoardMetrics.touch.bar, 44);
    expect(BoardMetrics.mouse.bar, 28);
    expect(BoardMetrics.screenMargin(390), 16);
    expect(BoardMetrics.screenMargin(820), 20);
    expect(BoardShape.of(12), isA<RoundedSuperellipseBorder>());
  });

  test('the canvas overlay uses the light accent and reads on paper', () {
    const paper = Color(0xFFFFFFFF);
    expect(BoardTheme.canvas.accent, BoardTheme.light.accent);
    expect(BoardTheme.canvas.guide, BoardTheme.light.guide);
    expect(BoardTheme.canvas.handleBorder, BoardTheme.light.accent);
    expect(_contrast(BoardTheme.canvas.accent, paper), greaterThan(4.5));
    expect(_contrast(BoardTheme.canvas.guide, paper), greaterThan(3));
    expect(BoardTheme.canvas.guide, isNot(BoardTheme.canvas.accent));
  });

  test('the theme data carries the tokens and the bundled font', () {
    for (final b in Brightness.values) {
      final data = boardThemeData(b);
      expect(data.brightness, b);
      expect(data.extension<BoardTheme>()!.brightness, b);
      expect(data.textTheme.bodyMedium!.fontFamily, contains('Inter'));
      expect(
        data.cupertinoOverrideTheme!.textTheme!.textStyle.fontFamily,
        contains('Inter'),
      );
    }
  });

  test('the theme data has no Material feedback and iOS transitions', () {
    final data = boardThemeData(Brightness.light);
    expect(data.splashFactory, NoSplash.splashFactory);
    expect(data.highlightColor.a, 0);
    expect(data.hoverColor.a, 0);
    for (final p in TargetPlatform.values) {
      expect(
        data.pageTransitionsTheme.builders[p],
        isA<CupertinoPageTransitionsBuilder>(),
        reason: '$p',
      );
    }
    expect(data.tooltipTheme.triggerMode, TooltipTriggerMode.manual);
  });

  testWidgets('scrolling bounces under a finger and clamps with a mouse', (
    tester,
  ) async {
    late ScrollPhysics touch, mouse;
    Widget probe(BoardDensity density, void Function(ScrollPhysics) out) =>
        BoardDensityScope(
          key: ValueKey(density),
          initial: density,
          child: Builder(
            builder: (context) {
              out(ScrollConfiguration.of(context).getScrollPhysics(context));
              return const SizedBox.expand();
            },
          ),
        );
    await tester.pumpWidget(host(probe(BoardDensity.touch, (p) => touch = p)));
    await tester.pumpWidget(host(probe(BoardDensity.mouse, (p) => mouse = p)));
    expect(touch, isA<BouncingScrollPhysics>());
    expect(mouse, isNot(isA<BouncingScrollPhysics>()));
    expect(
      const BoardScrollBehavior().dragDevices,
      isNot(contains(PointerDeviceKind.mouse)),
    );
  });

  testWidgets('a touch makes targets bigger, a mouse brings them back', (
    tester,
  ) async {
    late BoardDensity density;
    await tester.pumpWidget(
      host(
        BoardDensityScope(
          child: Builder(
            builder: (context) {
              density = BoardDensity.of(context);
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    expect(density.isTouch, isFalse);
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(density.isTouch, isTrue);
    expect(density.minTarget, greaterThanOrEqualTo(44));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.down(const Offset(10, 10));
    await mouse.up();
    await tester.pump();
    expect(density.isTouch, isFalse);
  });

  testWidgets('popovers keep the density of the place they open from', (
    tester,
  ) async {
    late BoardDensity inPopover;
    await tester.pumpWidget(
      host(
        BoardDensityScope(
          initial: BoardDensity.touch,
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showBoardPopover<void>(
                context: context,
                anchor: anchorRectOf(context),
                builder: (_) => Builder(
                  builder: (inner) {
                    inPopover = BoardDensity.of(inner);
                    return const SizedBox(width: 10, height: 10);
                  },
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(inPopover.isTouch, isTrue);
  });
}
