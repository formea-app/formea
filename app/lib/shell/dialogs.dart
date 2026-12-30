library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../cloud/account_sheet.dart';
import '../cloud/cloud_account.dart';
import '../cloud/cloud_status.dart';
import '../cloud/delete_account_sheet.dart';
import '../feedback/feedback_client.dart';
import '../feedback/feedback_sheet.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/plan_store.dart';
import '../plan/plus_owned_sheet.dart';
import '../plan/plus_pill.dart';
import '../plan/plus_sheet.dart';
import '../platform/url_opener.dart';
import '../platform/url_opener_scope.dart';
import '../storage/settings_store.dart';
import '../sync/cloud_sync.dart';
import 'backup_section.dart';
import 'command_ids.dart';
import 'language_sheet.dart';
import 'licenses_sheet.dart';
import 'notices.dart';
import 'shell_controller.dart' show ImportSummary, ShellController;

Future<String?> showRenameDialog(BuildContext context, String current) =>
    showBoardSheet<String>(
      context: context,
      size: BoardSheetSize.content,
      builder: (context) => _RenameSheet(current: current),
    );

class _RenameSheet extends StatefulWidget {
  const _RenameSheet({required this.current});

  final String current;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  late final TextEditingController _field =
      TextEditingController(text: widget.current)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.current.length,
        );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.renameTitle,
          onClose: () => closeRouteOf(context),
          trailing: BoardButton(
            key: const ValueKey('rename:ok'),
            label: l.renameConfirm,
            style: BoardButtonStyle.plain,
            size: BoardButtonSize.medium,
            onPressed: () => Navigator.of(context).pop(_field.text),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BoardSpace.l,
            BoardSpace.xs,
            BoardSpace.l,
            BoardSpace.l,
          ),
          child: BoardTextField(
            key: const ValueKey('rename:field'),
            controller: _field,
            label: l.renameLabel,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (v) => Navigator.of(context).pop(v),
          ),
        ),
      ],
    );
  }
}

Future<bool> showDeleteForeverDialog(BuildContext context, String title) {
  final l = AppL10n.of(context);
  return showBoardConfirm(
    context: context,
    title: l.deleteForeverTitle,
    message: l.deleteForeverBody(title),
    confirmLabel: l.deleteForeverAction,
    cancelLabel: l.dialogCancel,
    destructive: true,
  );
}

Future<bool> showImportDialog(BuildContext context, String fileName) {
  final l = AppL10n.of(context);
  return showBoardConfirm(
    context: context,
    title: l.importTitle,
    message: l.importBody(fileName),
    confirmLabel: l.importAction,
    cancelLabel: l.dialogCancel,
  );
}

Future<bool> showOpenLinkDialog(BuildContext context, Uri url) {
  final l = AppL10n.of(context);
  final address = '$url';
  return showBoardConfirm(
    context: context,
    title: l.openLinkTitle(url.host),
    message: address.length <= _addressShown
        ? address
        : '${address.substring(0, _addressShown)}…',
    confirmLabel: l.openLinkAction,
    cancelLabel: l.dialogCancel,
  );
}

const int _addressShown = 240;

String describeImportWarning(AppL10n l, ImportWarningKind kind) =>
    switch (kind) {
      ImportWarningKind.unknownShape => l.warnUnknownShape,
      ImportWarningKind.approximatedShape => l.warnApproximatedShape,
      ImportWarningKind.unsupportedStyle => l.warnUnsupportedStyle,
      ImportWarningKind.unsupportedArrow => l.warnUnsupportedArrow,
      ImportWarningKind.unresolvedEndpoint => l.warnUnresolvedEndpoint,
      ImportWarningKind.droppedLink => l.warnDroppedLink,
      ImportWarningKind.externalImage => l.warnExternalImage,
      ImportWarningKind.unreadableImage => l.warnUnreadableImage,
      ImportWarningKind.misplacedCell => l.warnMisplacedCell,
      ImportWarningKind.droppedContent => l.warnDroppedContent,
      ImportWarningKind.hiddenContent => l.warnHiddenContent,
      ImportWarningKind.unreadablePage => l.warnUnreadablePage,
      ImportWarningKind.missingIcons => l.warnMissingIcons,
    };

Future<String?> showImportWarningsDialog(
  BuildContext context,
  List<ImportWarning> warnings, {
  ImportSummary? summary,
  Future<String?> Function(String library)? libraryName,
  bool locked = false,
}) async {
  final missing = warnings
      .where((w) => w.kind == ImportWarningKind.missingIcons)
      .firstOrNull
      ?.detail;
  final name = missing == null ? null : await libraryName?.call(missing);
  if (!context.mounted) return null;
  final l = AppL10n.of(context);
  final counts = <ImportWarningKind, int>{};
  for (final w in warnings) {
    counts[w.kind] = (counts[w.kind] ?? 0) + w.count;
  }
  final number = NumberFormat.decimalPattern(l.localeName);
  final message = [
    if ((summary?.imported ?? 0) > 0) l.importSummaryWhere,
    if (warnings.any((w) => w.kind != ImportWarningKind.unreadablePage))
      l.importKeptNote,
    if (warnings.isNotEmpty) l.importWarningsIntro,
  ].join(' ');
  final add = await showBoardAlert<bool>(
    context: context,
    title: summary == null
        ? l.importWarningsTitle
        : l.importSummaryTitle(summary.imported, summary.total),
    message: message.isEmpty ? null : message,
    items: [
      for (final e in counts.entries)
        BoardAlertItem(
          label: describeImportWarning(l, e.key),
          value: number.format(e.value),
        ),
      for (final n in summary?.failures ?? const <ShellNotice>[])
        BoardAlertItem(label: describeNotice(l, n)),
    ],
    actions: [
      BoardAlertAction(
        label: l.importWarningsOk,
        value: false,
        isDefault: name == null,
        isCancel: true,
      ),
      if (name != null)
        BoardAlertAction(
          label: BoardL10n.of(context).addIconsOf(name),
          value: true,
          isDefault: true,
          locked: locked,
        ),
    ],
  );
  return add ?? false ? missing : null;
}

Future<void> showSettingsDialog(
  BuildContext context,
  SettingsStore store, {
  PlanStore? plan,
  CloudAccount? account,
  CloudSync? sync,
  UrlOpener links = const NoUrlOpener(),
  ValueChanged<String>? onJoined,
  ShellController? shell,
}) => showBoardSheet<void>(
  context: context,
  builder: (context) => _SettingsSheet(
    store: store,
    plan: plan,
    account: account,
    sync: sync,
    links: links,
    onJoined: onJoined,
    shell: shell,
  ),
);

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({
    required this.store,
    this.plan,
    this.account,
    this.sync,
    this.links = const NoUrlOpener(),
    this.onJoined,
    this.shell,
  });

  final SettingsStore store;
  final PlanStore? plan;
  final CloudAccount? account;
  final CloudSync? sync;
  final UrlOpener links;

  final ValueChanged<String>? onJoined;

  final ShellController? shell;

  GroupedSection _accountSection(BuildContext context, CloudAccount account) {
    final l = AppL10n.of(context);
    final profile = account.profile;
    if (!account.isSignedIn || profile == null) {
      return GroupedSection(
        header: l.settingsAccountSection,
        footer: l.settingsAccountFooter(AppBrand.plusName),
        children: [
          GroupedRow(
            key: const ValueKey('settings:account:signIn'),
            title: l.settingsAccountSignIn,
            icon: LucideIcons.circleUser,
            chevron: true,
            onTap: () => unawaited(showAccountSheet(context, account)),
          ),
        ],
      );
    }
    if (account.isDeviceAccount) {
      return GroupedSection(
        header: l.settingsAccountSection,
        footer: l.settingsDeviceAccountFooter(AppBrand.plusName),
        children: [
          GroupedRow(
            key: const ValueKey('settings:account:device'),
            title: l.settingsDeviceAccount,
            subtitle: l.settingsDeviceAccountDetail(AppBrand.plusName),
            icon: LucideIcons.smartphone,
          ),
          GroupedRow(
            key: const ValueKey('settings:account:addEmail'),
            title: l.settingsDeviceAccountAddEmail,
            icon: LucideIcons.mail,
            chevron: true,
            onTap: () => unawaited(showAccountSheet(context, account)),
          ),
          GroupedRow(
            key: const ValueKey('settings:account:delete'),
            title: l.settingsAccountDelete,
            icon: LucideIcons.userX,
            destructive: true,
            onTap: () => unawaited(
              showDeleteAccountSheet(context, account, links: links),
            ),
          ),
        ],
      );
    }
    final named = profile.name.trim().isNotEmpty;
    return GroupedSection(
      header: l.settingsAccountSection,
      children: [
        GroupedRow(
          key: const ValueKey('settings:account:who'),
          title: named ? profile.name : profile.email,
          subtitle: named ? profile.email : null,
          icon: LucideIcons.circleUser,
        ),
        GroupedRow(
          key: const ValueKey('settings:account:signOut'),
          title: l.settingsAccountSignOut,
          icon: LucideIcons.logOut,
          onTap: () => unawaited(account.signOut()),
        ),
        GroupedRow(
          key: const ValueKey('settings:account:delete'),
          title: l.settingsAccountDelete,
          icon: LucideIcons.userX,
          destructive: true,
          onTap: () =>
              unawaited(showDeleteAccountSheet(context, account, links: links)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([store, plan, account, sync]),
    builder: (context, _) {
      final l = AppL10n.of(context);
      final board = BoardL10n.of(context);
      final t = BoardTheme.of(context);
      final s = store.value;
      Widget check(bool on) => on
          ? Icon(LucideIcons.check, size: 20, color: t.accent)
          : const SizedBox(width: 20);
      GroupedRow choice<T>(
        String key,
        String title,
        T value,
        T selected,
        ValueChanged<T> pick,
      ) => GroupedRow(
        key: ValueKey(key),
        title: title,
        trailing: check(value == selected),
        onTap: () => pick(value),
      );
      final plan = this.plan;
      final account = this.account;
      final groups = [
        if (plan != null && PlusPill.shows(plan))
          GroupedSection(
            children: [
              if (plan.isPlus)
                GroupedRow(
                  key: const ValueKey('settings:plusOwned'),
                  title: l.plusOwnedTitle(AppBrand.plusName),
                  subtitle: l.settingsPlusOwnedDetail,
                  icon: LucideIcons.badgeCheck,
                  iconColor: t.accent,
                  chevron: true,
                  onTap: () => unawaited(showPlusOwnedSheet(context, plan)),
                )
              else
                GroupedRow(
                  key: const ValueKey('settings:plus'),
                  title: l.plusGet(AppBrand.plusName),
                  subtitle: plan.includesAi
                      ? l.settingsPlusDetailAi
                      : l.settingsPlusDetail,
                  icon: LucideIcons.sparkles,
                  iconColor: t.accent,
                  chevron: true,
                  onTap: () => unawaited(showPlusSheet(context, plan)),
                ),
            ],
          ),
        ?(account == null ? null : _accountSection(context, account)),
        if (sync case final sync?)
          cloudSettingsSection(context, sync, plan: plan, onJoined: onJoined),
        GroupedSection(
          header: l.settingsAppearance,
          children: [
            for (final (mode, label) in [
              (ThemeMode.system, l.themeSystem),
              (ThemeMode.light, l.themeLight),
              (ThemeMode.dark, l.themeDark),
            ])
              choice(
                'settings:theme:${mode.name}',
                label,
                mode,
                s.themeMode,
                (v) => store.update((x) => x.copyWith(themeMode: v)),
              ),
          ],
        ),
        GroupedSection(
          children: [
            GroupedRow(
              key: const ValueKey('settings:language'),
              title: l.settingsLanguage,
              icon: LucideIcons.languages,
              value: languageLabel(l, s.languageCode),
              chevron: true,
              onTap: () => unawaited(showLanguageSheet(context, store)),
            ),
          ],
        ),
        GroupedSection(
          header: l.settingsNewDocuments,
          children: [
            for (final p in BoardProfile.values)
              choice(
                'settings:profile:${p.id}',
                profileName(board, p),
                p,
                s.defaultProfile,
                (v) => store.update((x) => x.copyWith(defaultProfile: v)),
              ),
          ],
        ),
        GroupedSection(
          header: l.settingsPenSection,
          footer: l.settingsPenHint,
          children: [
            GroupedRow(
              title: l.settingsPen,
              trailing: BoardSwitch(
                key: const ValueKey('settings:pen'),
                value: s.penOnlyDrawing,
                semanticLabel: l.settingsPen,
                onChanged: (v) =>
                    store.update((x) => x.copyWith(penOnlyDrawing: v)),
              ),
            ),
          ],
        ),
        GroupedSection(
          footer: l.settingsRestHint,
          children: [
            GroupedRow(
              title: l.settingsRest,
              trailing: BoardSwitch(
                key: const ValueKey('settings:rest'),
                value: s.restHand,
                semanticLabel: l.settingsRest,
                onChanged: (v) => store.update((x) => x.copyWith(restHand: v)),
              ),
            ),
          ],
        ),
        GroupedSection(
          footer: l.settingsHoldHint,
          children: [
            GroupedRow(
              title: l.settingsHold,
              trailing: BoardSwitch(
                key: const ValueKey('settings:hold'),
                value: s.drawAndHold,
                semanticLabel: l.settingsHold,
                onChanged: (v) =>
                    store.update((x) => x.copyWith(drawAndHold: v)),
              ),
            ),
          ],
        ),
        GroupedSection(
          footer: l.settingsScribbleHint,
          children: [
            GroupedRow(
              title: l.settingsScribble,
              trailing: BoardSwitch(
                key: const ValueKey('settings:scribble'),
                value: s.scribbleErases,
                semanticLabel: l.settingsScribble,
                onChanged: (v) =>
                    store.update((x) => x.copyWith(scribbleErases: v)),
              ),
            ),
          ],
        ),
        if (shell case final shell?) BackupSection(shell: shell),
        GroupedSection(
          header: l.settingsHelpSection,
          children: [
            if (account != null)
              GroupedRow(
                key: const ValueKey('settings:feedback'),
                title: l.feedbackMenu,
                icon: LucideIcons.messageSquareText,
                chevron: true,
                onTap: () => unawaited(
                  showFeedbackSheet(context, FeedbackClient(account)),
                ),
              ),
            GroupedRow(
              key: const ValueKey('settings:terms'),
              title: l.plusTermsOfUse,
              icon: LucideIcons.fileText,
              onTap: () => unawaited(
                openWebPage(context, AppBrand.termsUrl, links: links),
              ),
            ),
            GroupedRow(
              key: const ValueKey('settings:privacy'),
              title: l.plusPrivacyPolicy,
              icon: LucideIcons.shieldCheck,
              onTap: () => unawaited(
                openWebPage(context, AppBrand.privacyUrl, links: links),
              ),
            ),
          ],
        ),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: l.settingsTitle,
            trailing: BoardButton(
              key: const ValueKey('settings:done'),
              label: l.settingsDone,
              style: BoardButtonStyle.plain,
              size: BoardButtonSize.medium,
              onPressed: () => closeRouteOf(context),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                BoardSpace.l,
                0,
                BoardSpace.l,
                BoardSpace.xl,
              ),
              children: [
                for (final g in groups) ...[
                  g,
                  const SizedBox(height: BoardSpace.l),
                ],
              ],
            ),
          ),
        ],
      );
    },
  );
}

Future<void> showAbout(BuildContext context) async {
  final l = AppL10n.of(context);
  final licences = await showBoardAlert<bool>(
    context: context,
    title: AppBrand.displayName,
    message: l.aboutBody,
    actions: [
      BoardAlertAction(label: l.aboutLicenses, value: true),
      BoardAlertAction(
        label: l.dialogOk,
        value: false,
        isDefault: true,
        isCancel: true,
      ),
    ],
  );
  if (licences == true && context.mounted) await showLicensesSheet(context);
}
