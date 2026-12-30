library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../brand.dart';
import '../cloud/account_sheet.dart';
import '../l10n/generated/app_l10n.dart';
import '../platform/page_session.dart';
import '../platform/url_opener_scope.dart';
import 'account_plan_bridge.dart';
import 'dodo_bridge.dart';
import 'payment_return.dart';
import 'plan.dart';
import 'plan_store.dart';
import 'plus_benefits.dart';
import 'plus_elsewhere.dart';
import 'plus_sheet_parts.dart';
import 'plus_welcome.dart';
import 'purchase_bridge.dart';

Future<bool> showPlusSheet(
  BuildContext context,
  PlanStore plan, {
  PlusFeature? reason,
  String? headline,
}) async {
  await showBoardSheet<void>(
    context: context,
    size: BoardSheetSize.content,
    contentMaxFraction: PlusSheet.phoneMaxFraction,
    builder: (_) => PlusSheet(plan: plan, reason: reason, headline: headline),
  );
  if (!context.mounted) return plan.isPlus;
  return await _welcome(context, plan) && plan.isPlus;
}

Future<bool> _welcome(BuildContext context, PlanStore plan) async {
  if (!plan.takeActivation()) return true;
  final exit = await showPlusWelcome(context, plan);
  return exit is PlusWelcomeStart;
}

enum PlusAnswer { plus, free, closed }

Future<PlusAnswer> showPlusChoiceSheet(
  BuildContext context,
  PlanStore plan, {
  required String headline,
  required String freeLabel,
  PlusFeature? reason,
}) async {
  final free = await showBoardSheet<bool>(
    context: context,
    size: BoardSheetSize.content,
    contentMaxFraction: PlusSheet.phoneMaxFraction,
    builder: (_) => PlusSheet(
      plan: plan,
      reason: reason,
      headline: headline,
      freeLabel: freeLabel,
    ),
  );
  if (plan.isPlus) {
    final carryOn = !context.mounted || await _welcome(context, plan);
    return carryOn ? PlusAnswer.plus : PlusAnswer.closed;
  }
  return free == true ? PlusAnswer.free : PlusAnswer.closed;
}

class PlusSheet extends StatefulWidget {
  const PlusSheet({
    super.key,
    required this.plan,
    this.reason,
    this.headline,
    this.freeLabel,
  });

  static const double pinAllMinHeight = 900;

  static const double phoneMaxFraction = 1;

  final PlanStore plan;

  final PlusFeature? reason;

  final String? headline;

  final String? freeLabel;

  @override
  State<PlusSheet> createState() => _PlusSheetState();
}

class _PlusSheetState extends State<PlusSheet> {
  List<PlanOffer>? _offers;
  String? _chosen;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.plan.addListener(_onPlan);
    unawaited(_load());
    unawaited(widget.plan.claim());
  }

  @override
  void dispose() {
    widget.plan.removeListener(_onPlan);
    super.dispose();
  }

  void _onPlan() {
    if (mounted && !_busy) setState(() {});
  }

  Future<void> _load() async {
    setState(() => _offers = null);
    final offers = await widget.plan.offers();
    if (!mounted) return;
    setState(() {
      _offers = offers;
      _chosen = offers.isEmpty ? null : offers.first.id;
    });
  }

  PlanOffer? get _offer {
    for (final o in _offers ?? const <PlanOffer>[]) {
      if (o.id == _chosen) return o;
    }
    return null;
  }

  ValueListenable<Uri?> get _checkoutPage => switch (widget.plan.bridge) {
    final DodoBridge dodo => dodo.checkoutPage,
    _ => const AlwaysStoppedAnimation<Uri?>(null),
  };

  void _close() => closeRouteOf(context);

  Future<void> _buy() async {
    final offer = _offer;
    if (offer == null || _busy) return;
    if (!await _signedInToBuy()) return;
    if (!mounted) return;
    if (widget.plan.isPlus) {
      _close();
      return;
    }
    setState(() => _busy = true);
    if (await widget.plan.claim()) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (!mounted) return;
    final outcome = await widget.plan.buy(offer);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case PurchaseOutcome.bought:
        _close();
      case PurchaseOutcome.failed:
        _say(AppL10n.of(context).plusFailed);
      case PurchaseOutcome.cancelled:
    }
  }

  Future<bool> _signedInToBuy() async {
    final bridge = widget.plan.bridge;
    if (bridge is! DodoBridge || !bridge.needsSignIn) return true;
    final page = platformPageSession();
    noteBuying(page, buying: true);
    final signedIn = await showAccountSheet(context, bridge.account);
    noteBuying(page, buying: false);
    if (!signedIn) return false;
    await widget.plan.refresh();
    return true;
  }

  Future<void> _restore() async {
    if (_busy) return;
    if (!await _signedInToBuy() || !mounted) return;
    setState(() => _busy = true);
    final active = await widget.plan.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (active) {
      _close();
    } else {
      _say(AppL10n.of(context).plusNothingToRestore);
    }
  }

  void _say(String message) =>
      unawaited(showBoardNotice(context, message: message));

  void _free() => Navigator.of(context).pop(true);

  String _headline(AppL10n l) => widget.headline ?? _reasonHeadline(l);

  String _reasonHeadline(AppL10n l) => switch (widget.reason) {
    null => l.plusHeadline,
    PlusFeature.allPapers => l.plusReasonPapers(AppBrand.plusName),
    PlusFeature.allCovers => l.plusReasonCovers(AppBrand.plusName),
    PlusFeature.documentTemplates => l.plusReasonTemplates(AppBrand.plusName),
    PlusFeature.externalLibraries => l.plusReasonLibraries(AppBrand.plusName),
    PlusFeature.customShapes => l.plusReasonShapes(AppBrand.plusName),
    PlusFeature.ai => l.plusReasonAi(AppBrand.plusName),
    PlusFeature.cloud => l.plusReasonCloud(AppBrand.plusName),
    PlusFeature.videoExport => l.plusReasonVideo(AppBrand.plusName),
  };

  PlusBenefitKind? get _asked => switch (widget.reason) {
    null => null,
    PlusFeature.allPapers || PlusFeature.allCovers => PlusBenefitKind.papers,
    PlusFeature.documentTemplates => PlusBenefitKind.templates,
    PlusFeature.externalLibraries ||
    PlusFeature.customShapes => PlusBenefitKind.libraries,
    PlusFeature.ai => PlusBenefitKind.ai,
    PlusFeature.cloud => PlusBenefitKind.cloud,
    PlusFeature.videoExport => PlusBenefitKind.video,
  };

  List<PlusBenefit> _benefits(AppL10n l) =>
      plusBenefits(l, widget.plan, first: _asked);

  bool _detailsFit(
    BuildContext context,
    BoxConstraints room,
    String headline,
    List<PlusBenefit> benefits,
  ) {
    if (!room.hasBoundedHeight || widget.plan.isPlus) return true;
    final width = room.maxWidth - 2 * BoardSpace.l;
    final painter = TextPainter(
      text: TextSpan(text: headline, style: BoardType.of(context).title3),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    var needed = BoardSpace.xs + painter.height + BoardSpace.m;
    painter.dispose();
    for (final b in benefits) {
      needed += PlusBenefitRow.detailedExtent(context, b, width);
    }
    return needed <= room.maxHeight;
  }

  String _commitment(AppL10n l, PlanOffer? offer) {
    if (offer == null) return l.plusTerms;
    final days = offer.trialDays;
    return switch (offer.kind) {
      OfferKind.lifetime => l.plusLifetimeNote,
      OfferKind.yearly when days > 0 => l.plusTrialThenYearly(
        days,
        offer.price,
      ),
      OfferKind.monthly when days > 0 => l.plusTrialThenMonthly(
        days,
        offer.price,
      ),
      OfferKind.yearly || OfferKind.monthly => l.plusTerms,
    };
  }

  List<Widget> _secondary(AppL10n l) => [
    Center(
      child: BoardButton(
        key: const ValueKey('plus:restore'),
        label: l.plusRestore,
        style: BoardButtonStyle.plain,
        size: BoardButtonSize.medium,
        onPressed: _busy ? null : _restore,
      ),
    ),
    Wrap(
      alignment: WrapAlignment.center,
      children: [
        BoardButton(
          key: const ValueKey('plus:termsOfUse'),
          label: l.plusTermsOfUse,
          style: BoardButtonStyle.plain,
          size: BoardButtonSize.small,
          onPressed: () => unawaited(openWebPage(context, AppBrand.termsUrl)),
        ),
        BoardButton(
          key: const ValueKey('plus:privacy'),
          label: l.plusPrivacyPolicy,
          style: BoardButtonStyle.plain,
          size: BoardButtonSize.small,
          onPressed: () => unawaited(openWebPage(context, AppBrand.privacyUrl)),
        ),
      ],
    ),
  ];

  Widget _compactSecondary(AppL10n l) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      BoardButton(
        key: const ValueKey('plus:restore'),
        label: l.plusRestore,
        style: BoardButtonStyle.plain,
        size: BoardButtonSize.small,
        onPressed: _busy ? null : _restore,
      ),
      BoardButton(
        key: const ValueKey('plus:termsOfUse'),
        label: l.plusTermsOfUse,
        style: BoardButtonStyle.plain,
        size: BoardButtonSize.small,
        onPressed: () => unawaited(openWebPage(context, AppBrand.termsUrl)),
      ),
      BoardButton(
        key: const ValueKey('plus:privacy'),
        label: l.plusPrivacyPolicy,
        style: BoardButtonStyle.plain,
        size: BoardButtonSize.small,
        onPressed: () => unawaited(openWebPage(context, AppBrand.privacyUrl)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final active = widget.plan.isPlus;
    final offers = _offers;
    final offer = _offer;
    final screen = MediaQuery.sizeOf(context);
    final phoneSheet = type.isTouch && screen.width < BoardLayout.mediumMin;
    final pinAll = !phoneSheet || screen.height >= PlusSheet.pinAllMinHeight;
    final saving = offers == null ? null : yearlySavingPercent(offers);
    final benefits = _benefits(l);
    final headline = active
        ? l.plusActiveTitle(AppBrand.plusName)
        : _headline(l);
    Widget scrolled({required bool details}) => Padding(
      padding: EdgeInsets.fromLTRB(
        BoardSpace.l,
        details ? BoardSpace.xs : 0,
        BoardSpace.l,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            headline,
            key: const ValueKey('plus:headline'),
            style: type.title3.copyWith(color: t.text),
          ),
          if (active) ...[
            const SizedBox(height: BoardSpace.xs),
            Text(
              l.plusActiveBody,
              style: type.callout.copyWith(color: t.textMuted),
            ),
          ],
          SizedBox(height: details ? BoardSpace.m : BoardSpace.xs),
          for (final b in benefits)
            PlusBenefitRow(
              key: ValueKey('plus:benefit:${b.kind.name}'),
              b,
              compact: !details,
            ),
        ],
      ),
    );
    final footer = Padding(
      padding: EdgeInsets.fromLTRB(
        BoardSpace.l,
        pinAll ? BoardSpace.s : BoardSpace.xs,
        BoardSpace.l,
        BoardSpace.s,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (active)
            BoardButton(
              key: const ValueKey('plus:done'),
              label: l.plusDone,
              expand: true,
              onPressed: _close,
            )
          else if (widget.plan.bridge case final AccountPlanBridge web)
            PlusElsewhere(
              plan: widget.plan,
              account: web.account,
              onActive: _close,
            )
          else if (offers == null)
            const SizedBox(height: 3 * PlusOfferRow.extent)
          else if (offers.isEmpty) ...[
            Text(
              l.plusUnavailable,
              key: const ValueKey('plus:unavailable'),
              style: type.callout.copyWith(color: t.textMuted),
            ),
            const SizedBox(height: BoardSpace.m),
            BoardButton(
              key: const ValueKey('plus:retry'),
              label: l.plusRetry,
              style: BoardButtonStyle.tinted,
              expand: true,
              onPressed: _load,
            ),
          ] else ...[
            for (final o in offers)
              PlusOfferRow(
                key: ValueKey('plus:offer:${o.id}'),
                offer: o,
                selected: o.id == _chosen,
                savingPercent: o.kind == OfferKind.yearly ? saving : null,
                dense: !pinAll,
                onTap: _busy ? null : () => setState(() => _chosen = o.id),
              ),
            const SizedBox(height: BoardSpace.xs),
            ValueListenableBuilder(
              valueListenable: _checkoutPage,
              builder: (context, page, _) => page != null
                  ? BoardButton(
                      key: const ValueKey('plus:checkoutPage'),
                      label: l.plusOpenCheckout,
                      expand: true,
                      onPressed: () => unawaited(openWebPage(context, '$page')),
                    )
                  : BoardButton(
                      key: const ValueKey('plus:buy'),
                      label: (offer?.trialDays ?? 0) > 0
                          ? l.plusStartTrial(offer!.trialDays)
                          : l.plusBuy,
                      expand: true,
                      busy: _busy,
                      onPressed: offer == null || _busy ? null : _buy,
                    ),
            ),
            const SizedBox(height: BoardSpace.s),
            PlusCommitment(
              key: const ValueKey('plus:terms'),
              text: _commitment(l, offer),
            ),
            if (widget.plan.bridge is DodoBridge)
              Text(
                l.plusDodoNote,
                key: const ValueKey('plus:seller'),
                textAlign: TextAlign.center,
                style: type.caption.copyWith(color: t.textFaint),
              ),
            if (widget.plan.isPreview)
              Text(
                l.plusPreviewNote,
                key: const ValueKey('plus:preview'),
                textAlign: TextAlign.center,
                style: type.caption.copyWith(color: t.textFaint),
              ),
            if (pinAll) ..._secondary(l) else _compactSecondary(l),
          ],
          if (!active && widget.freeLabel != null) ...[
            const SizedBox(height: BoardSpace.s),
            BoardButton(
              key: const ValueKey('plus:free'),
              label: widget.freeLabel!,
              style: BoardButtonStyle.gray,
              expand: true,
              onPressed: _busy ? null : _free,
            ),
          ],
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.plusTitle(AppBrand.plusName),
          onClose: _close,
        ),
        Flexible(
          child: LayoutBuilder(
            builder: (context, box) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: LayoutBuilder(
                    builder: (context, room) => SingleChildScrollView(
                      child: scrolled(
                        details:
                            !phoneSheet ||
                            _detailsFit(context, room, headline, benefits),
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight),
                  child: SingleChildScrollView(child: footer),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
