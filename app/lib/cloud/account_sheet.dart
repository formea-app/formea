library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import 'cloud_account.dart';
import 'sign_in_sheet.dart';
import 'social_sign_in.dart';

Future<bool> showAccountSheet(
  BuildContext context,
  CloudAccount account, {
  bool create = false,
  SocialSigner? social,
}) async {
  await showBoardSheet<void>(
    context: context,
    size: BoardSheetSize.content,
    builder: (_) =>
        SignInSheet(account: account, create: create, social: social),
  );
  return account.isSignedIn;
}

String describeAccountProblem(AppL10n l, AccountProblem p) => switch (p) {
  AccountProblem.network => l.accountProblemNetwork,
  AccountProblem.badCredentials => l.accountProblemCredentials,
  AccountProblem.emailTaken => l.accountProblemEmailTaken,
  AccountProblem.badEmail => l.accountProblemEmail,
  AccountProblem.badPassword => l.accountPasswordHint(minPasswordLength),
  AccountProblem.slowDown => l.accountProblemSlowDown,
  AccountProblem.signedOut => l.accountProblemSignedOut,
  AccountProblem.unavailable => l.accountProblemUnavailable,
};

class AccountSheet extends StatefulWidget {
  const AccountSheet({super.key, required this.account, this.create = false});

  final CloudAccount account;

  final bool create;

  @override
  State<AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<AccountSheet> {
  late bool _create = widget.create;
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _showPassword = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _email, _password]) {
      c.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  Future<void> _setStay(bool value) async {
    await widget.account.sessionLifetime?.setStaysSignedIn(value);
    if (mounted) setState(() {});
  }

  bool get _valid {
    final email = _email.text.trim();
    final pw = _password.text;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) return false;
    if (_create) {
      return _name.text.trim().isNotEmpty &&
          pw.length >= minPasswordLength &&
          pw.length <= maxPasswordLength;
    }
    return pw.isNotEmpty;
  }

  Future<void> _submit() async {
    if (_busy || !_valid) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final account = widget.account;
    final problem = _create
        ? await account.signUp(
            name: _name.text,
            email: _email.text,
            password: _password.text,
          )
        : await account.signIn(email: _email.text, password: _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    final l = AppL10n.of(context);
    if (problem == null) {
      final host = BoardNoticeHost.of(context);
      closeRouteOf(context);
      unawaited(
        host.show(
          message: l.accountSignedInNotice,
          icon: LucideIcons.circleCheck,
        ),
      );
      return;
    }
    unawaited(
      showBoardNotice(context, message: describeAccountProblem(l, problem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final fields = <Widget>[
      if (_create)
        BoardTextField(
          key: const ValueKey('account:name'),
          controller: _name,
          label: l.accountName,
          enabled: !_busy,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
        ),
      BoardTextField(
        key: const ValueKey('account:email'),
        controller: _email,
        label: l.accountEmail,
        enabled: !_busy,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.email],
      ),
      BoardTextField(
        key: const ValueKey('account:password'),
        controller: _password,
        label: l.accountPassword,
        enabled: !_busy,
        obscureText: !_showPassword,
        textInputAction: TextInputAction.done,
        autofillHints: [
          _create ? AutofillHints.newPassword : AutofillHints.password,
        ],
        onSubmitted: (_) => unawaited(_submit()),
        trailing: ChromeButton(
          key: const ValueKey('account:showPassword'),
          tooltip: _showPassword
              ? l.accountHidePassword
              : l.accountShowPassword,
          icon: _showPassword ? LucideIcons.eyeOff : LucideIcons.eye,
          onPressed: () => setState(() => _showPassword = !_showPassword),
        ),
      ),
    ];
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.l,
        BoardSpace.xs,
        BoardSpace.l,
        BoardSpace.m,
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.accountIntro(AppBrand.plusName),
              style: type.callout.copyWith(color: t.textMuted),
            ),
            const SizedBox(height: BoardSpace.m),
            BoardSegmented<bool>(
              key: const ValueKey('account:mode'),
              segments: [
                Segment(false, l.accountSignInTab),
                Segment(true, l.accountCreateTab),
              ],
              selected: _create,
              onChanged: _busy ? (_) {} : (v) => setState(() => _create = v),
            ),
            for (final f in fields) ...[
              const SizedBox(height: BoardSpace.m),
              f,
            ],
            if (_create) ...[
              const SizedBox(height: BoardSpace.xs),
              Text(
                l.accountPasswordHint(minPasswordLength),
                key: const ValueKey('account:passwordHint'),
                style: type.footnote.copyWith(color: t.textMuted),
              ),
            ],
            if (widget.account.sessionLifetime case final lifetime?) ...[
              const SizedBox(height: BoardSpace.s),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _busy ? null : () => _setStay(!lifetime.staysSignedIn),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.accountStaySignedIn,
                          style: type.callout.copyWith(color: t.text),
                        ),
                      ),
                      BoardSwitch(
                        key: const ValueKey('account:stay'),
                        value: lifetime.staysSignedIn,
                        onChanged: _busy ? (_) {} : _setStay,
                        semanticLabel: l.accountStaySignedIn,
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                l.accountStaySignedInHint,
                style: type.footnote.copyWith(color: t.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: _create ? l.accountCreateTitle : l.accountSignInTitle,
            onClose: () => closeRouteOf(context),
          ),
          Flexible(child: SingleChildScrollView(child: body)),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.l,
              0,
              BoardSpace.l,
              BoardSpace.m,
            ),
            child: BoardButton(
              key: const ValueKey('account:submit'),
              label: _create ? l.accountCreateAction : l.accountSignInAction,
              expand: true,
              busy: _busy,
              onPressed: _valid && !_busy ? () => unawaited(_submit()) : null,
            ),
          ),
        ],
      ),
    );
  }
}
