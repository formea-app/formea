library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'board_theme.dart';

ThemeData boardThemeData(Brightness brightness) {
  final t = brightness == Brightness.dark ? BoardTheme.dark : BoardTheme.light;
  final mouse = BoardType.mouse;
  final touch = BoardType.touch;
  final family = mouse.body.fontFamily;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: t.accent,
    onPrimary: t.onAccent,
    secondary: t.accent,
    onSecondary: t.onAccent,
    error: t.danger,
    onError: t.onAccent,
    surface: t.chrome,
    onSurface: t.text,
    onSurfaceVariant: t.textMuted,
    outline: t.border,
    outlineVariant: t.border,
    surfaceContainerHighest: t.chromeAlt,
  );
  const noOverlay = ButtonStyle(
    overlayColor: WidgetStatePropertyAll(Colors.transparent),
    splashFactory: NoSplash.splashFactory,
  );
  const cupertinoEverywhere = CupertinoPageTransitionsBuilder();
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: family,
    scaffoldBackgroundColor: t.chromeAlt,
    canvasColor: t.chrome,
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    focusColor: Colors.transparent,
    dividerColor: t.border,
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {for (final p in TargetPlatform.values) p: cupertinoEverywhere},
    ),
    cupertinoOverrideTheme: _cupertino(t, touch),
    extensions: [t],
  );
  final text = base.textTheme.apply(
    fontFamily: family,
    bodyColor: t.text,
    displayColor: t.text,
  );
  return base.copyWith(
    textTheme: text.copyWith(
      bodyMedium: text.bodyMedium?.copyWith(
        fontSize: BoardMetrics.controlFont,
        height: 1.3,
      ),
      bodySmall: text.bodySmall?.copyWith(
        fontSize: BoardMetrics.labelFont,
        color: t.textMuted,
      ),
      labelMedium: text.labelMedium?.copyWith(
        fontSize: BoardMetrics.labelFont,
        fontWeight: FontWeight.w500,
        color: t.textMuted,
      ),
      titleSmall: text.titleSmall?.copyWith(
        fontSize: BoardMetrics.titleFont,
        fontWeight: FontWeight.w600,
      ),
    ),
    textButtonTheme: const TextButtonThemeData(style: noOverlay),
    iconButtonTheme: const IconButtonThemeData(style: noOverlay),
    filledButtonTheme: const FilledButtonThemeData(style: noOverlay),
    elevatedButtonTheme: const ElevatedButtonThemeData(style: noOverlay),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: noOverlay),
    tooltipTheme: TooltipThemeData(
      triggerMode: TooltipTriggerMode.manual,
      waitDuration: const Duration(milliseconds: 450),
      textStyle: mouse.callout.copyWith(color: t.chrome),
      decoration: BoardShape.decoration(radius: 6, color: t.text),
      padding: const EdgeInsets.symmetric(
        horizontal: BoardSpace.s,
        vertical: BoardSpace.xs,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: t.accent,
      inactiveTrackColor: t.fillStrong,
      thumbColor: const Color(0xFFFFFFFF),
      overlayColor: Colors.transparent,
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(
        enabledThumbRadius: 14,
        elevation: 0,
        pressedElevation: 0,
      ),
      overlayShape: SliderComponentShape.noOverlay,
      showValueIndicator: ShowValueIndicator.never,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Color(0xFFFFFFFF)),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.accent : t.fillStrong,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: t.accent,
      selectionColor: t.accent.withValues(alpha: 0.3),
      selectionHandleColor: t.accent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.raised,
      modalBackgroundColor: t.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: t.textFaint,
      dragHandleSize: const Size(36, 5),
      shape: BoardShape.top(BoardRadii.sheet),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: BoardShape.of(BoardRadii.dialog),
      titleTextStyle: mouse.headline.copyWith(color: t.text),
      contentTextStyle: mouse.subhead.copyWith(color: t.textMuted),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(5),
      radius: const Radius.circular(2.5),
      thumbColor: WidgetStatePropertyAll(t.textFaint),
      trackVisibility: const WidgetStatePropertyAll(false),
    ),
  );
}

CupertinoThemeData _cupertino(BoardTheme t, BoardType type) {
  final body = type.body.copyWith(color: t.text);
  final action = type.body.copyWith(color: t.accent);
  return CupertinoThemeData(
    brightness: t.brightness,
    primaryColor: t.accent,
    primaryContrastingColor: t.onAccent,
    barBackgroundColor: t.glassTint,
    scaffoldBackgroundColor: t.chromeAlt,
    textTheme: CupertinoTextThemeData(
      primaryColor: t.accent,
      textStyle: body,
      actionTextStyle: action,
      actionSmallTextStyle: type.subhead.copyWith(color: t.accent),
      tabLabelTextStyle: type.caption.copyWith(color: t.textMuted),
      navTitleTextStyle: type.headline.copyWith(color: t.text),
      navLargeTitleTextStyle: type.largeTitle.copyWith(color: t.text),
      navActionTextStyle: action,
      pickerTextStyle: type.title3.copyWith(color: t.text),
      dateTimePickerTextStyle: type.title3.copyWith(color: t.text),
    ),
  );
}
