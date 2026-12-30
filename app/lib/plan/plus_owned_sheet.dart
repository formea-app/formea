library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';

import '../ai/ai_actions_left.dart';
import '../brand.dart';
import '../cloud/delete_account_sheet.dart'
    show appStoreSubscriptions, playSubscriptions;
import '../l10n/generated/app_l10n.dart';
import '../platform/url_opener_scope.dart';
import 'dodo_bridge.dart';
import 'plan.dart';
import 'plan_store.dart';
import 'plus_benefits.dart';

Uri? subscriptionsPageFor(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => appStoreSubscriptions,
  TargetPlatform.android => playSubscriptions,
  _ => null,
};

bool managesSubscription(BuildContext context, PlanStore plan) =>
    plan.isPlus &&
    !plan.isLifetime &&
    !plan.buysElsewhere &&
    (plan.bridge is DodoBridge ||
        subscriptionsPageFor(Theme.of(context).platform) != null);

Future<Uri?> openSubscription(BuildContext context, PlanStore plan) async {
  final bridge = plan.bridge;
  if (bridge is! DodoBridge) {
    final page = subscriptionsPageFor(Theme.of(context).platform);
    if (page != null) await openWebPage(context, '$page');
    return page;
  }
  final portal = await bridge.manage();
  if (!context.mounted) return null;
  final l = AppL10n.of(context);
  switch (portal) {
    case DodoPortalLink(:final url):
      await openWebPage(context, '$url');
      return url;
    case DodoPortalEmailed():
      unawaited(showBoardNotice(context, message: l.plusManageEmailed));
    case DodoPortalNone():
      unawaited(showBoardNotice(context, message: l.plusManageFromReceipt));
  }
  return null;
}

Future<void> showPlusOwnedSheet(BuildContext context, PlanStore plan) async {
  final route = await showBoardSheet<PlusBenefitRoute>(
    context: context,
    size: BoardSheetSize.content,
    builder: (_) => PlusOwnedSheet(plan: plan),
  );
  if (route != null) plan.tries?.tryIt(route);
}

class PlusOwnedSheet extends StatefulWidget {
  const PlusOwnedSheet({super.key, required this.plan});

  final PlanStore plan;

  @override
  State<PlusOwnedSheet> createState() => _PlusOwnedSheetState();
}

class _PlusOwnedSheetState extends State<PlusOwnedSheet> {
  bool _busy = false;
  bool _managing = false;

  Uri? _page;

  Future<void> _manage() async {
    if (_managing) return;
    if (_page case final page?) return openWebPage(context, '$page');
    setState(() => _managing = true);
    final page = await openSubscription(context, widget.plan);
    if (!mounted) return;
    setState(() {
      _managing = false;
      _page = page;
    });
  }

  void _close() => closeRouteOf(context);

  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final active = await widget.plan.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!active) {
      unawaited(
        showBoardNotice(
          context,
          message: AppL10n.of(context).plusNothingToRestore,
        ),
      );
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final plan = widget.plan;
    final tries = plan.tries;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.plusOwnedTitle(AppBrand.plusName),
          onClose: _close,
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.l,
              BoardSpace.xs,
              BoardSpace.l,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  plan.isLifetime ? l.plusOwnedLifetime : l.plusOwnedRenews,
                  key: const ValueKey('plusOwned:status'),
                  style: type.callout.copyWith(color: t.textMuted),
                ),
                const SizedBox(height: BoardSpace.xs),
                AiActionsLeft(load: plan.aiActionsLeft),
                const SizedBox(height: BoardSpace.s),
                for (final b in plusBenefits(l, plan))
                  PlusBenefitRow(
                    key: ValueKey('plusOwned:benefit:${b.kind.name}'),
                    b,
                    trailing:
                        tries != null && tries.canTry(plusBenefitRoute(b.kind))
                        ? BoardButton(
                            key: ValueKey('plusOwned:try:${b.kind.name}'),
                            label: l.plusTryIt,
                            style: BoardButtonStyle.tinted,
                            size: BoardButtonSize.small,
                            onPressed: () => Navigator.of(
                              context,
                            ).pop(plusBenefitRoute(b.kind)),
                          )
                        : null,
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BoardSpace.l,
            BoardSpace.s,
            BoardSpace.l,
            BoardSpace.s,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (managesSubscription(context, plan))
                BoardButton(
                  key: const ValueKey('plusOwned:manage'),
                  label: _page == null
                      ? l.plusOwnedManage
                      : l.plusOwnedOpenPage,
                  style: BoardButtonStyle.tinted,
                  expand: true,
                  busy: _managing,
                  onPressed: () => unawaited(_manage()),
                ),
              Center(
                child: BoardButton(
                  key: const ValueKey('plusOwned:restore'),
                  label: plan.buysElsewhere ? l.plusWebCheck : l.plusRestore,
                  style: BoardButtonStyle.plain,
                  size: BoardButtonSize.medium,
                  busy: _busy,
                  onPressed: _busy ? null : _restore,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
