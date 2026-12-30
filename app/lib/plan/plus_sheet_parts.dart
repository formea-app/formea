library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_l10n.dart';
import 'purchase_bridge.dart';

class PlusOfferRow extends StatelessWidget {
  const PlusOfferRow({
    super.key,
    required this.offer,
    required this.selected,
    required this.onTap,
    this.savingPercent,
    this.dense = false,
  });

  final bool dense;

  final PlanOffer offer;

  final bool selected;

  final VoidCallback? onTap;

  final int? savingPercent;

  static const double minHeight = 60;

  static const double extent = minHeight + BoardSpace.s;

  static const double denseMinHeight = 52;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final radius = BoardRadii.of(context).card;
    final (name, price) = switch (offer.kind) {
      OfferKind.yearly => (l.plusOfferYearly, l.plusPriceYearly(offer.price)),
      OfferKind.monthly => (
        l.plusOfferMonthly,
        l.plusPriceMonthly(offer.price),
      ),
      OfferKind.lifetime => (
        l.plusOfferLifetime,
        l.plusPriceLifetime(offer.price),
      ),
    };
    final saving = savingPercent;
    final perMonth = offer.kind == OfferKind.yearly ? offer.perMonth : null;
    final equivalent = perMonth == null
        ? null
        : l.plusPerMonthEquivalent(perMonth);
    final badges = [
      if (offer.trialDays > 0)
        _Badge(
          label: l.plusTrialBadge(offer.trialDays),
          background: t.accent,
          foreground: t.onAccent,
        ),
      if (saving != null)
        _Badge(
          key: const ValueKey('plus:saving'),
          label: l.plusSaveBadge(saving),
          background: t.accent.withValues(alpha: 0.15),
          foreground: t.accent,
        ),
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: dense ? BoardSpace.xs : BoardSpace.s),
      child: BoardPressable(
        onPressed: onTap,
        selected: selected,
        semanticLabel: [
          name,
          price,
          ?equivalent,
          if (saving != null) l.plusSaveBadge(saving),
          if (offer.trialDays > 0) l.plusTrialBadge(offer.trialDays),
        ].join(', '),
        shape: BoardShape.of(radius),
        child: DecoratedBox(
          decoration: BoardShape.decoration(
            radius: radius,
            color: selected ? t.selected : t.fill,
            side: BorderSide(
              color: selected ? t.accent : t.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: dense ? denseMinHeight : minHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: BoardSpace.m,
                vertical: dense ? BoardSpace.xs : BoardSpace.s,
              ),
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type.headline.copyWith(color: t.text),
                              ),
                              Text(
                                price,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type.subhead.copyWith(
                                  color: t.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (badges.isNotEmpty) ...[
                          const SizedBox(width: BoardSpace.s),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: box.maxWidth * 0.5,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (final (i, badge) in badges.indexed) ...[
                                  if (i > 0)
                                    const SizedBox(height: BoardSpace.xs),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: badge,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (equivalent != null)
                      Text(
                        equivalent,
                        key: const ValueKey('plus:perMonth'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.footnote.copyWith(color: t.textMuted),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: background,
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BoardSpace.s,
        vertical: 3,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: BoardType.of(
          context,
        ).caption.copyWith(color: foreground, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class PlusCommitment extends StatelessWidget {
  const PlusCommitment({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = BoardType.of(
      context,
    ).footnote.copyWith(color: BoardTheme.of(context).textMuted);
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final twoLines = 2 * painter.preferredLineHeight;
    painter.dispose();
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: twoLines),
      child: Text(text, textAlign: TextAlign.center, style: style),
    );
  }
}
