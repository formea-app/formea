library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import 'plan_store.dart';
import 'plus_owned_sheet.dart';
import 'plus_sheet.dart';

enum PlusPillStyle { regular, compact, glyph }

class PlusPill extends StatelessWidget {
  const PlusPill({
    super.key,
    required this.plan,
    this.id = 'home:plus',
    this.style = PlusPillStyle.regular,
  });

  final PlanStore plan;

  final String id;

  final PlusPillStyle style;

  static bool shows(PlanStore plan) => plan.sells;

  static const double _glyph = 16, _compactGlyph = 14;

  static TextStyle _textStyle(BuildContext context, PlusPillStyle style) {
    final type = BoardType.of(context);
    return style == PlusPillStyle.regular
        ? type.headline
        : type.footnote.copyWith(fontWeight: FontWeight.w600);
  }

  static double extent(
    BuildContext context, {
    PlusPillStyle style = PlusPillStyle.regular,
  }) {
    if (style == PlusPillStyle.glyph) {
      return BoardDensity.of(context).minTarget;
    }
    final text = textWidth(
      context,
      AppBrand.plusName,
      _textStyle(context, style),
    );
    final glyph = style == PlusPillStyle.regular ? _glyph : _compactGlyph;
    final pad = style == PlusPillStyle.regular ? BoardSpace.s : BoardSpace.xs;
    return 2 * pad + glyph + BoardSpace.xs + text;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: plan,
    builder: (context, _) {
      if (!shows(plan)) return const SizedBox.shrink();
      final t = BoardTheme.of(context);
      final l = AppL10n.of(context);
      final regular = style == PlusPillStyle.regular;
      final owned = plan.isPlus;
      final label = owned
          ? l.plusOwnedTitle(AppBrand.plusName)
          : l.plusGet(AppBrand.plusName);
      const white = Color(0xFFFFFFFF);
      final glyph = Icon(
        owned ? LucideIcons.badgeCheck : LucideIcons.sparkles,
        size: regular ? _glyph : _compactGlyph,
        color: owned ? t.accent : white,
      );
      final face = style == PlusPillStyle.glyph
          ? glyph
          : Padding(
              padding: EdgeInsets.symmetric(
                horizontal: regular ? BoardSpace.s : BoardSpace.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  glyph,
                  const SizedBox(width: BoardSpace.xs),
                  Text(
                    AppBrand.plusName,
                    maxLines: 1,
                    style: _textStyle(
                      context,
                      style,
                    ).copyWith(color: owned ? t.text : white),
                  ),
                ],
              ),
            );
      return ChromeButton(
        key: ValueKey(owned ? '${id}Owned' : id),
        tooltip: label,
        semanticLabel: label,
        round: true,
        fitContent: style != PlusPillStyle.glyph,
        onPressed: () => unawaited(
          owned
              ? showPlusOwnedSheet(context, plan)
              : showPlusSheet(context, plan),
        ),
        child: owned
            ? face
            : _OfferFace(round: style == PlusPillStyle.glyph, child: face),
      );
    },
  );
}

class _OfferFace extends StatelessWidget {
  const _OfferFace({required this.round, required this.child});

  final bool round;

  final Widget child;

  static const List<Color> _colors = [Color(0xFF2F6BFF), Color(0xFFE93D82)];

  @override
  Widget build(BuildContext context) => Container(
    height: 30,
    width: round ? 30 : null,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: _colors),
      borderRadius: BorderRadius.circular(15),
      boxShadow: [
        BoxShadow(
          color: _colors.last.withValues(alpha: 0.32),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

double textWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
