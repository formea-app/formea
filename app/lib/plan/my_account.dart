library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../cloud/account_sheet.dart';
import '../cloud/cloud_account.dart';
import '../cloud/delete_account_sheet.dart';
import '../l10n/generated/app_l10n.dart';
import '../platform/url_opener_scope.dart';
import 'plan_store.dart';
import 'plus_owned_sheet.dart';
import 'plus_pill.dart';
import 'plus_sheet.dart';

String accountInitial(CloudAccount account) {
  final who = account.profile;
  if (who == null || account.isDeviceAccount) return '';
  final text = who.name.trim().isNotEmpty ? who.name.trim() : who.email.trim();
  return text.isEmpty ? '' : text.characters.first.toUpperCase();
}

class AccountButton extends StatelessWidget {
  const AccountButton({
    super.key,
    required this.account,
    required this.plan,
    required this.onSettings,
  });

  final CloudAccount account;

  final PlanStore plan;

  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: account,
    builder: (context, _) {
      final l = AppL10n.of(context);
      if (!account.isSignedIn) {
        return ChromeButton(
          key: const ValueKey('home:signIn'),
          tooltip: l.accountSignInAction,
          icon: LucideIcons.circleUser,
          onPressed: () => unawaited(showAccountSheet(context, account)),
        );
      }
      return ChromeButton(
        key: const ValueKey('home:account'),
        tooltip: l.settingsAccountSection,
        semanticLabel: l.settingsAccountSection,
        round: true,
        onPressed: () => unawaited(
          showMyAccount(context, account, plan, onSettings: onSettings),
        ),
        child: AccountFace(account: account),
      );
    },
  );
}

class AccountFace extends StatelessWidget {
  const AccountFace({super.key, required this.account, this.size = 28});

  final CloudAccount account;

  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = accountInitial(account);
    const white = Color(0xFFFFFFFF);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: BoardTheme.of(context).accent,
          shape: BoxShape.circle,
        ),
        child: initial.isEmpty
            ? Icon(LucideIcons.user, size: size * 0.6, color: white)
            : Text(
                initial,
                textScaler: TextScaler.noScaling,
                style: BoardType.of(context).headline.copyWith(
                  color: white,
                  fontSize: size * 0.5,
                  height: 1,
                ),
              ),
      ),
    );
  }
}

Future<void> showMyAccount(
  BuildContext context,
  CloudAccount account,
  PlanStore plan, {
  required VoidCallback onSettings,
}) => showBoardSheet<void>(
  context: context,
  size: BoardSheetSize.content,
  builder: (_) =>
      MyAccountSheet(account: account, plan: plan, onSettings: onSettings),
);

class MyAccountSheet extends StatefulWidget {
  const MyAccountSheet({
    super.key,
    required this.account,
    required this.plan,
    required this.onSettings,
  });

  final CloudAccount account;

  final PlanStore plan;

  final VoidCallback onSettings;

  @override
  State<MyAccountSheet> createState() => _MyAccountSheetState();
}

class _MyAccountSheetState extends State<MyAccountSheet> {
  bool _managing = false;
  bool _leaving = false;
  Uri? _page;

  @override
  void initState() {
    super.initState();
    widget.account.addListener(_onAccount);
  }

  @override
  void dispose() {
    widget.account.removeListener(_onAccount);
    super.dispose();
  }

  void _onAccount() {
    if (mounted && !widget.account.isSignedIn) closeRouteOf(context);
  }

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

  Future<void> _signOut() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    await widget.account.signOut();
    if (mounted) setState(() => _leaving = false);
  }

  void _settings() {
    closeRouteOf(context);
    widget.onSettings();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.account, widget.plan]),
    builder: (context, _) {
      final l = AppL10n.of(context);
      final t = BoardTheme.of(context);
      final account = widget.account;
      final plan = widget.plan;
      const wait = CupertinoActivityIndicator();
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: l.settingsAccountSection,
            onClose: () => closeRouteOf(context),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                BoardSpace.l,
                BoardSpace.xs,
                BoardSpace.l,
                BoardSpace.l,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Who(account: account, plan: plan),
                  const SizedBox(height: BoardSpace.l),
                  if (PlusPill.shows(plan)) ...[
                    GroupedSection(
                      children: [
                        if (plan.isPlus)
                          GroupedRow(
                            key: const ValueKey('account:plusOwned'),
                            title: l.plusOwnedTitle(AppBrand.plusName),
                            icon: LucideIcons.badgeCheck,
                            onTap: () =>
                                unawaited(showPlusOwnedSheet(context, plan)),
                          )
                        else
                          GroupedRow(
                            key: const ValueKey('account:plus'),
                            title: l.plusGet(AppBrand.plusName),
                            subtitle: plan.includesAi
                                ? l.settingsPlusDetailAi
                                : l.settingsPlusDetail,
                            icon: LucideIcons.sparkles,
                            onTap: () =>
                                unawaited(showPlusSheet(context, plan)),
                          ),
                        if (managesSubscription(context, plan))
                          GroupedRow(
                            key: const ValueKey('account:manage'),
                            title: _page == null
                                ? l.plusOwnedManage
                                : l.plusOwnedOpenPage,
                            icon: LucideIcons.creditCard,
                            trailing: _managing ? wait : null,
                            onTap: () => unawaited(_manage()),
                          ),
                      ],
                    ),
                    const SizedBox(height: BoardSpace.l),
                  ],
                  GroupedSection(
                    children: [
                      if (account.isDeviceAccount)
                        GroupedRow(
                          key: const ValueKey('account:addEmail'),
                          title: l.settingsDeviceAccountAddEmail,
                          icon: LucideIcons.mail,
                          onTap: () =>
                              unawaited(showAccountSheet(context, account)),
                        ),
                      GroupedRow(
                        key: const ValueKey('account:settings'),
                        title: l.settingsTitle,
                        icon: LucideIcons.settings,
                        iconColor: t.textMuted,
                        onTap: _settings,
                      ),
                      if (!account.isDeviceAccount)
                        GroupedRow(
                          key: const ValueKey('account:signOut'),
                          title: l.settingsAccountSignOut,
                          icon: LucideIcons.logOut,
                          iconColor: t.textMuted,
                          chevron: false,
                          trailing: _leaving ? wait : null,
                          onTap: () => unawaited(_signOut()),
                        ),
                    ],
                  ),
                  const SizedBox(height: BoardSpace.l),
                  GroupedSection(
                    children: [
                      GroupedRow(
                        key: const ValueKey('account:delete'),
                        title: l.settingsAccountDelete,
                        destructive: true,
                        onTap: () => unawaited(
                          showDeleteAccountSheet(
                            context,
                            account,
                            links: UrlOpenerScope.of(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _Who extends StatelessWidget {
  const _Who({required this.account, required this.plan});

  final CloudAccount account;
  final PlanStore plan;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final who = account.profile;
    final device = account.isDeviceAccount;
    final named = !device && (who?.name.trim().isNotEmpty ?? false);
    final title = device
        ? l.settingsDeviceAccount
        : named
        ? who!.name.trim()
        : who?.email ?? '';
    final detail = device
        ? l.settingsDeviceAccountDetail(AppBrand.plusName)
        : named
        ? who!.email
        : null;
    return Row(
      key: const ValueKey('account:who'),
      children: [
        AccountFace(account: account, size: 48),
        const SizedBox(width: BoardSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.headline.copyWith(color: t.text),
              ),
              if (detail != null)
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.footnote.copyWith(color: t.textMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
