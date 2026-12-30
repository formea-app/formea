library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart' show SelectableText;
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../platform/url_opener.dart';
import 'account_sheet.dart';
import 'cloud_account.dart';

final Uri appStoreSubscriptions = Uri.parse(
  'https://apps.apple.com/account/subscriptions',
);

final Uri playSubscriptions = Uri.parse(
  'https://play.google.com/store/account/subscriptions',
);

Future<bool> showDeleteAccountSheet(
  BuildContext context,
  CloudAccount account, {
  UrlOpener links = const NoUrlOpener(),
}) async {
  final deleted = await showBoardSheet<bool>(
    context: context,
    size: BoardSheetSize.content,
    builder: (_) => DeleteAccountSheet(account: account, links: links),
  );
  return deleted ?? false;
}

class DeleteAccountSheet extends StatefulWidget {
  const DeleteAccountSheet({
    super.key,
    required this.account,
    this.links = const NoUrlOpener(),
  });

  final CloudAccount account;

  final UrlOpener links;

  @override
  State<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<DeleteAccountSheet> {
  bool _busy = false;

  Future<void> _delete() async {
    if (_busy) return;
    setState(() => _busy = true);
    final problem = await widget.account.deleteAccount();
    if (!mounted) return;
    setState(() => _busy = false);
    final l = AppL10n.of(context);
    if (problem == null) {
      final host = BoardNoticeHost.of(context);
      Navigator.of(context).pop(true);
      unawaited(host.show(message: l.accountDeletedNotice));
      return;
    }
    unawaited(
      showBoardNotice(context, message: describeAccountProblem(l, problem)),
    );
  }

  Widget _store(String key, String name, Uri url) {
    final type = BoardType.of(context);
    final t = BoardTheme.of(context);
    if (widget.links.canOpen) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: BoardButton(
          key: ValueKey('deleteAccount:$key'),
          label: name,
          icon: LucideIcons.externalLink,
          style: BoardButtonStyle.plain,
          size: BoardButtonSize.medium,
          onPressed: () => unawaited(widget.links.open(url)),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: BoardSpace.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: type.subhead.copyWith(
              color: t.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          SelectableText(
            url.toString(),
            key: ValueKey('deleteAccount:$key'),
            style: type.footnote.copyWith(color: t.accent),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final email = widget.account.profile?.email ?? '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.accountDeleteTitle,
          onClose: _busy ? null : () => closeRouteOf(context),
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
                  widget.account.isDeviceAccount
                      ? l.accountDeleteBodyDevice
                      : l.accountDeleteBody(email),
                  style: type.callout.copyWith(color: t.text),
                ),
                const SizedBox(height: BoardSpace.m),
                Text(
                  l.accountDeleteStore(AppBrand.plusName),
                  key: const ValueKey('deleteAccount:storeNote'),
                  style: type.callout.copyWith(color: t.textMuted),
                ),
                const SizedBox(height: BoardSpace.xs),
                _store('appStore', l.accountStoreApple, appStoreSubscriptions),
                _store('play', l.accountStoreGoogle, playSubscriptions),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BoardSpace.l,
            0,
            BoardSpace.l,
            BoardSpace.m,
          ),
          child: BoardButton(
            key: const ValueKey('deleteAccount:confirm'),
            label: l.accountDeleteAction,
            destructive: true,
            expand: true,
            busy: _busy,
            onPressed: _busy ? null : () => unawaited(_delete()),
          ),
        ),
      ],
    );
  }
}
