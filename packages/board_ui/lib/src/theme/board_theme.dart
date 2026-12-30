library;

import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';

export 'board_type.dart';
export 'metrics.dart';
export 'scroll_behavior.dart';
export 'shape.dart';
export 'theme_data.dart';

const Color _lightAccent = Color(0xFF2456FF);
const Color _lightGuide = Color(0xFFE5484D);

@immutable
final class BoardTheme extends ThemeExtension<BoardTheme> {
  const BoardTheme({
    required this.brightness,
    required this.accent,
    required this.onAccent,
    required this.chrome,
    required this.chromeAlt,
    required this.raised,
    required this.fill,
    required this.fillStrong,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.danger,
    required this.guide,
    required this.glassTint,
    required this.scrim,
  });

  static const BoardTheme light = BoardTheme(
    brightness: Brightness.light,
    accent: _lightAccent,
    onAccent: Color(0xFFFFFFFF),
    chrome: Color(0xFFFFFFFF),
    chromeAlt: Color(0xFFF2F2F7),
    raised: Color(0xFFFFFFFF),
    fill: Color(0x1F787880),
    fillStrong: Color(0x33787880),
    border: Color(0x4A3C3C43),
    text: Color(0xFF000000),
    textMuted: Color(0x993C3C43),
    textFaint: Color(0x4D3C3C43),
    danger: Color(0xFFFF3B30),
    guide: _lightGuide,
    glassTint: Color(0xB8FFFFFF),
    scrim: Color(0x33000000),
  );

  static const BoardTheme dark = BoardTheme(
    brightness: Brightness.dark,
    accent: Color(0xFF5C80FF),
    onAccent: Color(0xFFFFFFFF),
    chrome: Color(0xFF1C1C1E),
    chromeAlt: Color(0xFF000000),
    raised: Color(0xFF2C2C2E),
    fill: Color(0x3D787880),
    fillStrong: Color(0x5C787880),
    border: Color(0xA6545458),
    text: Color(0xFFFFFFFF),
    textMuted: Color(0x99EBEBF5),
    textFaint: Color(0x4DEBEBF5),
    danger: Color(0xFFFF453A),
    guide: Color(0xFFFF7A7E),
    glassTint: Color(0xB81C1C1E),
    scrim: Color(0x73000000),
  );

  static const BoardViewTheme canvas = BoardViewTheme(
    accent: _lightAccent,
    guide: _lightGuide,
    handleBorder: _lightAccent,
    textSelection: Color(0x552456FF),
  );

  final Brightness brightness;

  final Color accent;

  final Color onAccent;

  final Color chrome;

  final Color chromeAlt;

  final Color raised;

  final Color fill;

  final Color fillStrong;

  final Color border;

  final Color text;

  final Color textMuted;

  final Color textFaint;

  final Color danger;

  final Color guide;

  final Color glassTint;

  final Color scrim;

  Color get onTint => const Color(0xFFFFFFFF);

  Color get glassSolid => chrome.withValues(alpha: 0.92);

  Color get hover => fill;

  Color get selected => accent.withValues(alpha: 0.15);

  List<BoxShadow> get floatingShadow {
    final dark = brightness == Brightness.dark;
    return [
      BoxShadow(
        color: dark ? const Color(0x3D000000) : const Color(0x0F000000),
        offset: const Offset(0, 1),
        blurRadius: 2,
      ),
      BoxShadow(
        color: dark ? const Color(0x5C000000) : const Color(0x1A000000),
        offset: const Offset(0, 8),
        blurRadius: 24,
      ),
    ];
  }

  List<BoxShadow> get thumbShadow => const [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 6),
  ];

  static BoardTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<BoardTheme>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  BoardTheme copyWith({
    Brightness? brightness,
    Color? accent,
    Color? onAccent,
    Color? chrome,
    Color? chromeAlt,
    Color? raised,
    Color? fill,
    Color? fillStrong,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? textFaint,
    Color? danger,
    Color? guide,
    Color? glassTint,
    Color? scrim,
  }) => BoardTheme(
    brightness: brightness ?? this.brightness,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    chrome: chrome ?? this.chrome,
    chromeAlt: chromeAlt ?? this.chromeAlt,
    raised: raised ?? this.raised,
    fill: fill ?? this.fill,
    fillStrong: fillStrong ?? this.fillStrong,
    border: border ?? this.border,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textFaint: textFaint ?? this.textFaint,
    danger: danger ?? this.danger,
    guide: guide ?? this.guide,
    glassTint: glassTint ?? this.glassTint,
    scrim: scrim ?? this.scrim,
  );

  @override
  BoardTheme lerp(BoardTheme? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return BoardTheme(
      brightness: t < 0.5 ? brightness : other.brightness,
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      chrome: mix(chrome, other.chrome),
      chromeAlt: mix(chromeAlt, other.chromeAlt),
      raised: mix(raised, other.raised),
      fill: mix(fill, other.fill),
      fillStrong: mix(fillStrong, other.fillStrong),
      border: mix(border, other.border),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      textFaint: mix(textFaint, other.textFaint),
      danger: mix(danger, other.danger),
      guide: mix(guide, other.guide),
      glassTint: mix(glassTint, other.glassTint),
      scrim: mix(scrim, other.scrim),
    );
  }
}
