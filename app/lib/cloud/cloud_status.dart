library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/plan_store.dart';
import '../plan/plus_sheet.dart';
import '../sync/cloud_sync.dart';
import 'share_sheet.dart';

String describeCloudState(AppL10n l, CloudSyncState state) => switch (state) {
  CloudSyncState.synced => l.cloudStatusSynced,
  CloudSyncState.syncing => l.cloudStatusSyncing,
  CloudSyncState.offline => l.cloudStatusOffline,
  CloudSyncState.needsPlus => l.cloudStatusNeedsPlus(AppBrand.plusName),
  CloudSyncState.signedOut => l.cloudStatusOffline,
};

IconData cloudStateIcon(CloudSyncState state) => switch (state) {
  CloudSyncState.synced => LucideIcons.cloudCheck,
  CloudSyncState.syncing => LucideIcons.cloudSync,
  CloudSyncState.offline => LucideIcons.cloudOff,
  CloudSyncState.needsPlus || CloudSyncState.signedOut => LucideIcons.cloud,
};

GroupedSection cloudSettingsSection(
  BuildContext context,
  CloudSync sync, {
  PlanStore? plan,
  ValueChanged<String>? onJoined,
}) {
  final l = AppL10n.of(context);
  final state = sync.state;
  final signedOut = state == CloudSyncState.signedOut;
  final needsPlus =
      state == CloudSyncState.needsPlus && !(plan?.isPlus ?? false);
  return GroupedSection(
    header: l.cloudSection,
    footer: switch (state) {
      CloudSyncState.signedOut => null,
      CloudSyncState.needsPlus => l.cloudFooterNeedsPlus(AppBrand.plusName),
      CloudSyncState.offline => l.cloudFooterOffline,
      _ => l.cloudFooterOn,
    },
    children: [
      if (!signedOut)
        GroupedRow(
          key: const ValueKey('settings:cloud:status'),
          title: l.cloudSection,
          icon: cloudStateIcon(state),
          value: describeCloudState(l, state),
          chevron: needsPlus && plan != null && plan.sells,
          onTap: needsPlus
              ? (plan != null && plan.sells
                    ? () => unawaited(showPlusSheet(context, plan))
                    : null)
              : () => unawaited(sync.syncNow()),
        ),
      GroupedRow(
        key: const ValueKey('settings:cloud:join'),
        title: l.cloudJoin,
        icon: LucideIcons.userPlus,
        chevron: true,
        onTap: () async {
          final document = await showJoinSheet(context, sync);
          if (document == null || onJoined == null) return;
          if (context.mounted) closeRouteOf(context);
          onJoined(document);
        },
      ),
    ],
  );
}

class CloudStatusButton extends StatelessWidget {
  const CloudStatusButton({
    super.key,
    required this.sync,
    required this.onOpen,
  });

  final CloudSync sync;

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: sync,
    builder: (context, _) {
      final state = sync.state;
      if (state == CloudSyncState.signedOut) return const SizedBox.shrink();
      final l = AppL10n.of(context);
      return ChromeButton(
        key: const ValueKey('home:cloud'),
        tooltip: l.cloudStatusTooltip(describeCloudState(l, state)),
        icon: cloudStateIcon(state),
        onPressed: onOpen,
      );
    },
  );
}
