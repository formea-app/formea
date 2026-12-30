library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';

import '../brand.dart';
import '../cloud/account_sheet.dart';
import '../cloud/cloud_account.dart';
import '../l10n/generated/app_l10n.dart';
import '../platform/url_opener_scope.dart';
import 'plan_store.dart';

class PlusElsewhere extends StatefulWidget {
  const PlusElsewhere({
    super.key,
    required this.plan,
    required this.account,
    required this.onActive,
  });

  final PlanStore plan;

  final CloudAccount account;

  final VoidCallback onActive;

  @override
  State<PlusElsewhere> createState() => _PlusElsewhereState();
}

class _PlusElsewhereState extends State<PlusElsewhere> {
  bool _busy = false;

  Future<void> _check() async {
    if (_busy) return;
    setState(() => _busy = true);
    final active = await widget.plan.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (active) {
      widget.onActive();
    } else {
      unawaited(
        showBoardNotice(
          context,
          message: AppL10n.of(context).plusWebNotYet(AppBrand.plusName),
        ),
      );
    }
  }

  Future<void> _signIn() async {
    if (_busy) return;
    final signedIn = await showAccountSheet(context, widget.account);
    if (!mounted || !signedIn) return;
    await _check();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final signedIn = widget.account.isSignedIn;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.plusWebBody(AppBrand.plusName, AppBrand.displayName),
          key: const ValueKey('plus:web:body'),
          style: type.callout.copyWith(color: t.textMuted),
        ),
        const SizedBox(height: BoardSpace.m),
        BoardButton(
          key: ValueKey(signedIn ? 'plus:web:check' : 'plus:web:signIn'),
          label: signedIn ? l.plusWebCheck : l.plusWebSignIn,
          expand: true,
          busy: _busy,
          onPressed: _busy
              ? null
              : () => unawaited(signedIn ? _check() : _signIn()),
        ),
        const SizedBox(height: BoardSpace.xs),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            BoardButton(
              key: const ValueKey('plus:web:pricing'),
              label: l.plusWebPricing,
              style: BoardButtonStyle.plain,
              size: BoardButtonSize.medium,
              onPressed: () =>
                  unawaited(openWebPage(context, AppBrand.pricingUrl)),
            ),
            BoardButton(
              key: const ValueKey('plus:web:download'),
              label: l.plusWebDownload,
              style: BoardButtonStyle.plain,
              size: BoardButtonSize.medium,
              onPressed: () =>
                  unawaited(openWebPage(context, AppBrand.downloadUrl)),
            ),
          ],
        ),
      ],
    );
  }
}
