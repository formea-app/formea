library;

import 'dart:math' as math;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import 'plan.dart';
import 'plan_store.dart';

enum PlusBenefitKind { ai, cloud, share, video, papers, templates, libraries }

PlusBenefitRoute plusBenefitRoute(PlusBenefitKind kind) => switch (kind) {
  PlusBenefitKind.ai => PlusBenefitRoute.ai,
  PlusBenefitKind.cloud || PlusBenefitKind.share => PlusBenefitRoute.cloud,
  PlusBenefitKind.video => PlusBenefitRoute.video,
  PlusBenefitKind.papers => PlusBenefitRoute.papers,
  PlusBenefitKind.templates => PlusBenefitRoute.templates,
  PlusBenefitKind.libraries => PlusBenefitRoute.libraries,
};

List<PlusBenefit> plusBenefits(
  AppL10n l,
  PlanStore plan, {
  PlusBenefitKind? first,
}) {
  final rows = [
    if (plan.includesAi)
      PlusBenefit(
        kind: PlusBenefitKind.ai,
        icon: LucideIcons.sparkles,
        title: l.plusBenefitAi,
        detail: l.plusBenefitAiDetail,
      ),
    if (plan.includesCloud) ...[
      PlusBenefit(
        kind: PlusBenefitKind.cloud,
        icon: LucideIcons.cloud,
        title: l.plusBenefitCloud,
        detail: l.plusBenefitCloudDetail,
      ),
      PlusBenefit(
        kind: PlusBenefitKind.share,
        icon: LucideIcons.userPlus,
        title: l.plusBenefitShare,
        detail: l.plusBenefitShareDetail,
      ),
    ],
    if (plan.includesVideo)
      PlusBenefit(
        kind: PlusBenefitKind.video,
        icon: LucideIcons.clapperboard,
        title: l.plusBenefitVideo,
        detail: l.plusBenefitVideoDetail,
      ),
    PlusBenefit(
      kind: PlusBenefitKind.papers,
      icon: LucideIcons.notebookText,
      title: l.plusBenefitPapers,
      detail: l.plusBenefitPapersDetail,
    ),
    PlusBenefit(
      kind: PlusBenefitKind.templates,
      icon: LucideIcons.layoutTemplate,
      title: l.plusBenefitTemplates,
      detail: l.plusBenefitTemplatesDetail,
    ),
    PlusBenefit(
      kind: PlusBenefitKind.libraries,
      icon: LucideIcons.library,
      title: l.plusBenefitLibraries,
      detail: l.plusBenefitLibrariesDetail,
    ),
  ];
  final at = rows.indexWhere((r) => r.kind == first);
  if (at > 0) rows.insert(0, rows.removeAt(at));
  return rows;
}

@immutable
final class PlusBenefit {
  const PlusBenefit({
    required this.kind,
    required this.icon,
    required this.title,
    required this.detail,
  });

  final PlusBenefitKind kind;

  final IconData icon;

  final String title;

  final String detail;
}

class PlusBenefitRow extends StatelessWidget {
  const PlusBenefitRow(
    this.benefit, {
    super.key,
    this.trailing,
    this.compact = false,
  });

  final PlusBenefit benefit;

  final Widget? trailing;

  final bool compact;

  static const double compactHeight = 36;

  static const double _square = 36, _compactSquare = 24;

  static TextStyle _titleStyle(BoardType type, BoardTheme t) =>
      type.callout.copyWith(color: t.text, fontWeight: FontWeight.w600);

  static TextStyle _detailStyle(BoardType type, BoardTheme t) =>
      type.footnote.copyWith(color: t.textMuted);

  static double detailedExtent(
    BuildContext context,
    PlusBenefit benefit,
    double width,
  ) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final textWidth = math.max(0.0, width - _square - BoardSpace.m);
    double height(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: textWidth);
      final h = painter.height;
      painter.dispose();
      return h;
    }

    final text =
        height(benefit.title, _titleStyle(type, t)) +
        height(benefit.detail, _detailStyle(type, t));
    return math.max(_square, text) + BoardSpace.s;
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final square = compact ? _compactSquare : _square;
    final glyph = DecoratedBox(
      decoration: BoardShape.decoration(
        radius: compact ? 7 : BoardRadii.of(context).field,
        color: t.selected,
      ),
      child: SizedBox.square(
        dimension: square,
        child: Icon(benefit.icon, size: compact ? 14 : 18, color: t.accent),
      ),
    );
    final end = [
      if (trailing case final Widget end) ...[
        const SizedBox(width: BoardSpace.s),
        end,
      ],
    ];
    if (compact) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: compactHeight),
        child: Row(
          children: [
            glyph,
            const SizedBox(width: BoardSpace.s + 2),
            Expanded(
              child: Text(
                benefit.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _titleStyle(type, t),
              ),
            ),
            ...end,
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: BoardSpace.s),
      child: Row(
        children: [
          glyph,
          const SizedBox(width: BoardSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(benefit.title, style: _titleStyle(type, t)),
                Text(benefit.detail, style: _detailStyle(type, t)),
              ],
            ),
          ),
          ...end,
        ],
      ),
    );
  }
}
