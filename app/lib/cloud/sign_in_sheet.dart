library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart'
    show AppleLogoPainter;

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../platform/page_session.dart';
import 'account_sheet.dart';
import 'cloud_account.dart';
import 'social_platform.dart';
import 'social_sign_in.dart';
import 'web_social_sign_in.dart';

String describeSocialProblem(
  AppL10n l,
  SocialProvider provider,
  AccountProblem problem,
) => switch (problem) {
  AccountProblem.emailTaken => l.accountSocialEmailTaken,
  AccountProblem.network ||
  AccountProblem.slowDown => describeAccountProblem(l, problem),
  _ => l.accountSocialFailed(switch (provider) {
    SocialProvider.apple => 'Apple',
    SocialProvider.google => 'Google',
  }),
};

class SignInSheet extends StatefulWidget {
  const SignInSheet({
    super.key,
    required this.account,
    this.create = false,
    this.social,
    this.providers,
  });

  final CloudAccount account;

  final bool create;

  final SocialSigner? social;

  final List<SocialProvider>? providers;

  @override
  State<SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends State<SignInSheet> {
  bool _email = false;
  SocialProvider? _busy;
  late final SocialSigner _social = widget.social ?? _platformSigner();

  SocialSigner _platformSigner() {
    final page = platformPageSession();
    return page == null
        ? SocialSignIn(
            account: widget.account,
            platform: DeviceSocialPlatform(),
          )
        : WebSocialSignIn(account: widget.account, page: page);
  }

  List<SocialProvider> get _providers =>
      widget.providers ??
      (kIsWeb ? webSocialProviders : socialProvidersFor(defaultTargetPlatform));

  Future<void> _signIn(SocialProvider provider) async {
    if (_busy != null) return;
    setState(() => _busy = provider);
    final outcome = await _social.signIn(provider);
    if (!mounted) return;
    setState(() => _busy = null);
    final l = AppL10n.of(context);
    switch (outcome) {
      case SocialSignedIn():
        final host = BoardNoticeHost.of(context);
        closeRouteOf(context);
        unawaited(
          host.show(
            message: l.accountSignedInNotice,
            icon: LucideIcons.circleCheck,
          ),
        );
      case SocialCancelled():
        break;
      case SocialFailed(:final problem):
        unawaited(
          showBoardNotice(
            context,
            message: describeSocialProblem(l, provider, problem),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final providers = _providers;
    if (_email || providers.isEmpty) {
      return AccountSheet(account: widget.account, create: widget.create);
    }
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final busy = _busy != null;
    final buttons = <Widget>[
      for (final p in providers)
        switch (p) {
          SocialProvider.apple => AppleSignInButton(
            key: const ValueKey('account:apple'),
            label: l.accountContinueApple,
            busy: _busy == p,
            onPressed: busy ? null : () => unawaited(_signIn(p)),
          ),
          SocialProvider.google => GoogleSignInButton(
            key: const ValueKey('account:google'),
            label: l.accountContinueGoogle,
            busy: _busy == p,
            onPressed: busy ? null : () => unawaited(_signIn(p)),
          ),
        },
      _SignInButton(
        key: const ValueKey('account:withEmail'),
        label: l.accountContinueEmail,
        background: t.accent,
        foreground: t.onAccent,
        mark: (size) =>
            Icon(LucideIcons.mail, size: size * 1.15, color: t.onAccent),
        onPressed: busy ? null : () => setState(() => _email = true),
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.accountSignInTitle,
          onClose: () => closeRouteOf(context),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.l,
              BoardSpace.xs,
              BoardSpace.l,
              BoardSpace.m,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.accountIntro(AppBrand.plusName),
                  style: type.callout.copyWith(color: t.textMuted),
                ),
                for (final b in buttons) ...[
                  const SizedBox(height: BoardSpace.m),
                  b,
                ],
                if (widget.account.isDeviceAccount) ...[
                  const SizedBox(height: BoardSpace.m),
                  Text(
                    l.settingsDeviceAccountFooter(AppBrand.plusName),
                    key: const ValueKey('account:deviceNote'),
                    style: type.footnote.copyWith(color: t.textMuted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;

  final VoidCallback? onPressed;

  final bool busy;

  @override
  Widget build(BuildContext context) {
    final dark = BoardTheme.of(context).brightness == Brightness.dark;
    final fg = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    return _SignInButton(
      label: label,
      background: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
      foreground: fg,
      busy: busy,
      onPressed: onPressed,
      mark: (size) {
        final logo = size * 1.1;
        return Padding(
          padding: EdgeInsets.only(bottom: logo * 0.12),
          child: SizedBox(
            width: logo * 25 / 31,
            height: logo,
            child: CustomPaint(painter: AppleLogoPainter(color: fg)),
          ),
        );
      },
    );
  }
}

final Uint8List? googleMark = () {
  const encoded = String.fromEnvironment('FORMEA_GOOGLE_MARK');
  if (encoded.isEmpty) return null;
  try {
    return base64Decode(encoded);
  } on FormatException {
    return null;
  }
}();

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.logo,
  });

  final String label;

  final VoidCallback? onPressed;

  final bool busy;

  final Uint8List? logo;

  @override
  Widget build(BuildContext context) {
    final picture = logo ?? googleMark;
    return _SignInButton(
      label: label,
      background: const Color(0xFFFFFFFF),
      foreground: const Color(0xFF1F1F1F),
      border: const Color(0xFF747775),
      busy: busy,
      onPressed: onPressed,
      mark: picture == null
          ? null
          : (size) => Image.memory(
              picture,
              width: size * 1.2,
              height: size * 1.2,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
    );
  }
}

class _SignInButton extends StatelessWidget {
  const _SignInButton({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.mark,
    this.border,
    this.busy = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? border;

  final Widget Function(double size)? mark;

  final VoidCallback? onPressed;

  final bool busy;

  static const double minHeight = 44;

  @override
  Widget build(BuildContext context) {
    final style = BoardType.of(
      context,
    ).headline.copyWith(color: foreground, fontWeight: FontWeight.w600);
    final size = style.fontSize!;
    final shape = BoardShape.of(BoardRadii.capsule);
    final line = border;
    final drawn = mark;
    return Opacity(
      opacity: onPressed == null && !busy ? 0.5 : 1,
      child: BoardPressable(
        onPressed: busy ? null : onPressed,
        semanticLabel: label,
        effect: PressEffect.darken,
        shape: shape,
        child: Container(
          height: max(BoardMetrics.of(context).prominent, minHeight),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: ShapeDecoration(color: background, shape: shape),
          foregroundDecoration: line == null
              ? null
              : ShapeDecoration(
                  shape: BoardShape.of(
                    BoardRadii.capsule,
                    side: BorderSide(color: line),
                  ),
                ),
          child: Center(
            child: busy
                ? CupertinoActivityIndicator(
                    color: foreground,
                    radius: size * 0.55,
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (drawn != null) ...[
                        drawn(size),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
