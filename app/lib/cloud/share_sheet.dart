library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/plan.dart';
import '../plan/plan_store.dart';
import '../plan/plus_sheet.dart';
import '../platform/link_share.dart';
import '../sync/cloud_sync.dart';
import '../sync/sync_links.dart';
import 'account_sheet.dart';
import 'cloud_account.dart';

Future<void> showShareSheet(
  BuildContext context,
  CloudSync sync,
  String id, {
  PlanStore? plan,
  LinkShare? share,
}) => showBoardSheet<void>(
  context: context,
  size: BoardSheetSize.content,
  builder: (_) => ShareSheet(
    sync: sync,
    id: id,
    plan: plan,
    share: share ?? platformLinkShare(),
  ),
);

Future<String?> showJoinSheet(
  BuildContext context,
  CloudSync sync, {
  String? link,
}) => showBoardSheet<String>(
  context: context,
  size: BoardSheetSize.content,
  builder: (_) => JoinSheet(sync: sync, link: link),
);

String describeShareProblem(AppL10n l, ShareProblem p) => switch (p) {
  ShareProblem.signedOut => l.accountProblemSignedOut,
  ShareProblem.needsPlus => l.shareNeedsPlus(AppBrand.plusName),
  ShareProblem.planPending => l.shareProblemPlanPending(AppBrand.plusName),
  ShareProblem.ownerNeedsPlus => l.shareProblemOwnerNeedsPlus(
    AppBrand.plusName,
  ),
  ShareProblem.notOwner => l.shareProblemNotOwner,
  ShareProblem.badLink => l.shareProblemBadLink,
  ShareProblem.expired => l.shareProblemExpired,
  ShareProblem.full => l.shareProblemFull,
  ShareProblem.slowDown => l.accountProblemSlowDown,
  ShareProblem.network => l.shareProblemNetwork,
  ShareProblem.unavailable => l.accountProblemUnavailable,
};

ShareProblem? shareProblemOf(AccountProblem? p) => switch (p) {
  null => null,
  AccountProblem.network => ShareProblem.network,
  AccountProblem.slowDown => ShareProblem.slowDown,
  AccountProblem.signedOut => ShareProblem.signedOut,
  _ => ShareProblem.unavailable,
};

String describeRole(AppL10n l, CloudRole role) => switch (role) {
  CloudRole.owner => l.shareRoleOwner,
  CloudRole.editor => l.shareRoleEdit,
  CloudRole.viewer => l.shareRoleView,
};

class ShareSheet extends StatefulWidget {
  const ShareSheet({
    super.key,
    required this.sync,
    required this.id,
    this.plan,
    this.share,
  });

  final CloudSync sync;

  final String id;

  final PlanStore? plan;

  final LinkShare? share;

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  CloudRole _role = CloudRole.editor;
  List<ProjectPerson>? _people;
  bool _busy = false;

  CloudSync get _sync => widget.sync;

  @override
  void initState() {
    super.initState();
    _sync.addListener(_changed);
    unawaited(_loadPeople());
  }

  @override
  void dispose() {
    _sync.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _loadPeople() async {
    if (_sync.linkOf(widget.id) == null) return;
    final got = await _sync.people(widget.id);
    if (!mounted) return;
    setState(() => _people = got.value);
  }

  Future<bool> _run(
    Future<ShareProblem?> Function() action, {
    String? done,
  }) async {
    if (_busy) return false;
    setState(() => _busy = true);
    final problem = await action();
    if (!mounted) return problem == null;
    setState(() => _busy = false);
    final l = AppL10n.of(context);
    final message = problem == null ? done : describeShareProblem(l, problem);
    if (message != null) {
      unawaited(showBoardNotice(context, message: message));
    }
    return problem == null;
  }

  Future<void> _signIn() async {
    if (await showAccountSheet(context, _sync.account)) {
      unawaited(_sync.syncNow());
    }
  }

  Future<bool> _ready() async {
    final account = _sync.account;
    final plan = widget.plan;
    final sells = plan != null && plan.sells;
    final mayMake = account.makesDeviceAccounts && !account.needsSignInAgain;
    if (!account.isSignedIn && (!sells || !mayMake)) {
      if (!await showAccountSheet(context, account) || !mounted) return false;
    }
    if (sells && !plan.isPlus) {
      if (account.isSignedIn && _sync.serverPlus == null) {
        await _sync.syncNow();
        if (!mounted) return false;
      }
      if (_sync.serverPlus != true) {
        final plus = await showPlusSheet(
          context,
          plan,
          reason: PlusFeature.cloud,
        );
        if (!plus || !mounted) return false;
      }
    }
    return true;
  }

  Future<ShareProblem?> _account() async {
    if (_sync.account.isSignedIn) return null;
    return shareProblemOf(await _sync.account.ensureDeviceAccount());
  }

  Future<void> _shareLink({required bool copy}) async {
    if (_busy || !await _ready() || !mounted) return;
    Uri? link;
    await _run(() async {
      final account = await _account();
      if (account != null) return account;
      final cloud = await _sync.ensureInCloud(widget.id);
      if (cloud.problem != null) return cloud.problem;
      final got = await _sync.createInvite(widget.id, _role);
      link = got.value;
      return got.problem;
    });
    final made = link;
    if (!mounted) return;
    if (made == null) return;
    unawaited(_loadPeople());
    final share = widget.share;
    if (!copy && share != null) {
      try {
        await share(made);
        return;
      } on Object {}
    }
    await Clipboard.setData(ClipboardData(text: made.toString()));
    if (!mounted) return;
    unawaited(
      showBoardNotice(context, message: AppL10n.of(context).shareLinkCopied),
    );
  }

  Future<void> _remove(ProjectPerson p) async {
    final l = AppL10n.of(context);
    final yes = await showBoardConfirm(
      context: context,
      title: l.shareRemoveTitle(p.name),
      message: l.shareRemoveBody,
      confirmLabel: l.shareRemoveAction,
      cancelLabel: l.dialogCancel,
      destructive: true,
    );
    if (!yes || !mounted) return;
    if (await _run(() => _sync.removePerson(widget.id, p.id))) {
      await _loadPeople();
    }
  }

  Future<void> _leaveOrDelete({required bool owner}) async {
    final l = AppL10n.of(context);
    final yes = await showBoardConfirm(
      context: context,
      title: owner ? l.shareDeleteTitle : l.shareLeaveTitle,
      message: owner ? l.shareDeleteBody : l.shareLeaveBody,
      confirmLabel: owner ? l.shareDeleteAction : l.shareLeave,
      cancelLabel: l.dialogCancel,
      destructive: true,
    );
    if (!yes || !mounted) return;
    final ok = await _run(
      () => owner ? _sync.deleteCloudCopy(widget.id) : _sync.leave(widget.id),
    );
    if (ok && mounted) closeRouteOf(context);
  }

  String _nameOf(AppL10n l, ProjectPerson p) {
    final unnamed = p.name.trim().isEmpty || p.name == deviceAccountName;
    if (p.isMe) return unnamed ? l.shareMe : l.shareYou(p.name);
    return unnamed ? l.shareUnnamed : p.name;
  }

  List<Widget> _invite(BuildContext context) {
    final l = AppL10n.of(context);
    final plan = widget.plan;
    final needsPlus =
        plan != null && plan.sells && !plan.isPlus && _sync.serverPlus != true;
    final sends = widget.share != null;
    return [
      _Muted(l.shareIntro),
      const SizedBox(height: BoardSpace.m),
      BoardSegmented<CloudRole>(
        key: const ValueKey('share:role'),
        segments: [
          Segment(CloudRole.editor, l.shareRoleEdit),
          Segment(CloudRole.viewer, l.shareRoleView),
        ],
        selected: _role,
        onChanged: (r) => setState(() => _role = r),
      ),
      const SizedBox(height: BoardSpace.m),
      if (sends) ...[
        BoardButton(
          key: const ValueKey('share:send'),
          label: l.shareSendLink,
          icon: LucideIcons.share,
          expand: true,
          busy: _busy,
          onPressed: _busy ? null : () => unawaited(_shareLink(copy: false)),
        ),
        const SizedBox(height: BoardSpace.s),
      ],
      BoardButton(
        key: const ValueKey('share:copy'),
        label: l.shareCopyLink,
        icon: LucideIcons.link,
        style: sends ? BoardButtonStyle.gray : BoardButtonStyle.prominent,
        expand: true,
        busy: !sends && _busy,
        onPressed: _busy ? null : () => unawaited(_shareLink(copy: true)),
      ),
      const SizedBox(height: BoardSpace.s),
      _Muted(
        needsPlus ? l.shareNeedsPlus(AppBrand.plusName) : l.shareLinkFooter,
      ),
      if (!_sync.account.isSignedIn)
        BoardButton(
          key: const ValueKey('share:signIn'),
          label: l.shareHaveAccount,
          style: BoardButtonStyle.plain,
          onPressed: _busy ? null : () => unawaited(_signIn()),
        ),
    ];
  }

  List<Widget> _shared(BuildContext context, CloudLink link) {
    final l = AppL10n.of(context);
    final owner = link.role == CloudRole.owner;
    final people = _people;
    return [
      if (owner)
        ..._invite(context)
      else if (link.role == CloudRole.viewer)
        _Muted(l.shareViewOnly),
      const SizedBox(height: BoardSpace.l),
      GroupedSection(
        header: l.sharePeopleSection,
        children: [
          for (final p in people ?? const <ProjectPerson>[])
            GroupedRow(
              key: ValueKey('share:person:${p.id}'),
              title: _nameOf(l, p),
              icon: LucideIcons.circleUser,
              value: describeRole(l, p.role),
              onTap: owner && !p.isMe && p.role != CloudRole.owner
                  ? () => unawaited(_remove(p))
                  : null,
            ),
        ],
      ),
      GroupedSection(
        children: [
          if (owner)
            GroupedRow(
              key: const ValueKey('share:revoke'),
              title: l.shareRevoke,
              icon: LucideIcons.unlink,
              onTap: _busy
                  ? null
                  : () => unawaited(
                      _run(
                        () => _sync.revokeInvites(widget.id),
                        done: l.shareRevoked,
                      ),
                    ),
            ),
          GroupedRow(
            key: ValueKey(owner ? 'share:delete' : 'share:leave'),
            title: owner ? l.shareDelete : l.shareLeave,
            icon: owner ? LucideIcons.cloudOff : LucideIcons.logOut,
            destructive: true,
            onTap: _busy ? null : () => unawaited(_leaveOrDelete(owner: owner)),
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final link = _sync.account.isSignedIn ? _sync.linkOf(widget.id) : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.shareTitle,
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
              children: link == null
                  ? _invite(context)
                  : _shared(context, link),
            ),
          ),
        ),
      ],
    );
  }
}

class JoinSheet extends StatefulWidget {
  const JoinSheet({super.key, required this.sync, this.link});

  final CloudSync sync;

  final String? link;

  @override
  State<JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends State<JoinSheet> {
  late final TextEditingController _link = TextEditingController(
    text: widget.link,
  );
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _link.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  bool get _valid => CloudSharing.tokenIn(_link.text) != null;

  Future<void> _join() async {
    if (_busy || !_valid) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final account = widget.sync.account;
    ShareProblem? stopped;
    if (!account.isSignedIn) {
      if (account.makesDeviceAccounts && !account.needsSignInAgain) {
        stopped = shareProblemOf(await account.ensureDeviceAccount());
      } else if (!await showAccountSheet(context, account, create: true)) {
        if (mounted) setState(() => _busy = false);
        return;
      }
    }
    final (:document, :problem) = stopped == null
        ? await widget.sync.join(_link.text)
        : (document: null, problem: stopped);
    if (!mounted) return;
    setState(() => _busy = false);
    final l = AppL10n.of(context);
    if (problem == null) {
      final host = BoardNoticeHost.of(context);
      closeRouteOf(context, document);
      if (document == null) {
        unawaited(
          host.show(message: l.joinDone, icon: LucideIcons.circleCheck),
        );
      }
      return;
    }
    unawaited(
      showBoardNotice(context, message: describeShareProblem(l, problem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: l.joinTitle,
            onClose: () => closeRouteOf(context),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.l,
              BoardSpace.xs,
              BoardSpace.l,
              BoardSpace.m,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Muted(widget.link == null ? l.joinIntro : l.joinInvitedIntro),
                if (widget.link == null) ...[
                  const SizedBox(height: BoardSpace.m),
                  BoardTextField(
                    key: const ValueKey('join:link'),
                    controller: _link,
                    label: l.joinField,
                    enabled: !_busy,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => unawaited(_join()),
                  ),
                ],
                const SizedBox(height: BoardSpace.m),
                BoardButton(
                  key: const ValueKey('join:submit'),
                  label: l.joinAction,
                  expand: true,
                  busy: _busy,
                  onPressed: _valid && !_busy ? () => unawaited(_join()) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: BoardType.of(
      context,
    ).callout.copyWith(color: BoardTheme.of(context).textMuted),
  );
}
