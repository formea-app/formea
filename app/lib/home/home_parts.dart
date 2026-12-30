library;

import 'dart:async';
import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;

import '../feedback/feedback_client.dart';
import '../feedback/feedback_sheet.dart';
import '../l10n/generated/app_l10n.dart';
import '../shell/app_menu.dart';
import '../shell/command_ids.dart';
import '../shell/menus.dart';
import '../shell/shell_controller.dart';
import '../templates/templates.dart';
import 'entry_card.dart';
import 'tool_cards.dart';

List<AppMenuEntry> homeNewEntries(BuildContext context, ShellController shell) {
  final l = AppL10n.of(context);
  final board = BoardL10n.of(context);
  final platform = Theme.of(context).platform;
  final touch = BoardDensity.of(context).isTouch;
  final templatesLocked = shell.services.plan.templatesLocked;
  List<AppMenuEntry> commands(List<MenuNode> nodes) => appMenuEntries(
    context,
    shell,
    nodes,
    platform: platform,
    shortcuts: !touch,
  );
  return [
    for (final profile in homeTools)
      AppMenuAction(
        key: ValueKey('new:${profile.id}'),
        label: profileName(board, profile),
        icon: profileIcon(profile),
        onSelected: profile == BoardProfile.notebook
            ? () => unawaited(shell.newNotebook())
            : () => unawaited(shell.createDocument(profile: profile)),
      ),
    const AppMenuGap(),
    AppMenuAction(
      key: const ValueKey('new:quickPage'),
      label: l.homeQuickPage,
      icon: LucideIcons.penLine,
      onSelected: shell.quickPage,
    ),
    ...commands(const [CommandEntry(ShellCommand.importPdf)]),
    const AppMenuGap(),
    ...commands(const [
      CommandEntry(ShellCommand.open),
      CommandEntry(ShellCommand.importDrawio),
    ]),
    const AppMenuGap(),
    AppSubmenu(
      key: const ValueKey('new:templates'),
      label: l.homeAllTemplates,
      icon: LucideIcons.layoutTemplate,
      entries: [
        for (final tpl in documentTemplates)
          AppMenuAction(
            key: ValueKey('new:template:${tpl.id}'),
            label: tpl.label(l),
            icon: profileIcon(tpl.profile),
            locked: templatesLocked,
            onSelected: () => unawaited(shell.createDocument(template: tpl)),
          ),
      ],
    ),
  ];
}

List<AppMenuEntry> homeMoreEntries(
  BuildContext context,
  ShellController shell, {
  required int trashCount,
  required VoidCallback onTrash,
}) {
  final l = AppL10n.of(context);
  final platform = Theme.of(context).platform;
  final touch = BoardDensity.of(context).isTouch;
  final recent = shell.services.settings.value.recentFiles;
  final sessions = shell.sessions;
  final openLibraries = LibraryManagerScope.maybeOf(context);
  List<AppMenuEntry> commands(List<MenuNode> nodes) => appMenuEntries(
    context,
    shell,
    nodes,
    platform: platform,
    shortcuts: !touch,
  );
  return [
    ...commands([
      const CommandEntry(ShellCommand.open),
      if (recent.isNotEmpty)
        SubmenuEntry(l.menuOpenRecent, [
          for (final path in recent)
            CommandEntry(
              ShellCommand.openRecent,
              argument: path,
              label: p.basename(path),
            ),
        ]),
      const CommandEntry(ShellCommand.importDrawio),
      const CommandEntry(ShellCommand.importPdf),
    ]),
    if (openLibraries != null)
      AppMenuAction(
        key: const ValueKey('home:libraries'),
        label: l.menuLibraries,
        icon: LucideIcons.library,
        onSelected: () => openLibraries(context),
      ),
    if (sessions.isNotEmpty) ...[
      const AppMenuGap(),
      ...commands([
        SubmenuEntry(l.menuOpenDocuments, [
          for (var i = 0; i < sessions.length; i++)
            CommandEntry(
              ShellCommand.showDocument,
              argument: i,
              label: shell.displayTitle(sessions[i]),
            ),
        ]),
      ]),
    ],
    if (trashCount > 0) ...[
      const AppMenuGap(),
      AppMenuAction(
        key: const ValueKey('home:trashMenu'),
        label: l.homeTrash,
        icon: LucideIcons.trash2,
        shortcut: '$trashCount',
        onSelected: onTrash,
      ),
    ],
    const AppMenuGap(),
    ...commands(const [CommandEntry(ShellCommand.settings)]),
    if (shell.services.cloud case final cloud?)
      AppMenuAction(
        key: const ValueKey('home:feedback'),
        label: l.feedbackMenu,
        icon: LucideIcons.messageSquareText,
        onSelected: () =>
            unawaited(showFeedbackSheet(context, FeedbackClient(cloud))),
      ),
    ...commands(const [CommandEntry(ShellCommand.about)]),
  ];
}

Color profileTint(BoardProfile profile, BoardTheme t) => switch (profile) {
  BoardProfile.board => const Color(0xFFF2A516),
  BoardProfile.diagram => t.accent,
  BoardProfile.sketch => const Color(0xFFAF52DE),
  BoardProfile.notebook => const Color(0xFF34A853),
};

class HomeTemplates extends StatelessWidget {
  const HomeTemplates({super.key, required this.shell});

  final ShellController shell;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: shell.services.plan,
    builder: (context, _) => _row(context),
  );

  Widget _row(BuildContext context) {
    final l = AppL10n.of(context);
    final locked = shell.services.plan.templatesLocked;
    return CardShelf(
      shelfKey: const ValueKey('home:templates'),
      count: documentTemplates.length,
      cardWidth: BoardDensity.of(context).isTouch ? 128 : 112,
      card: (i, width) => _TemplateCard(
        key: ValueKey('template:${documentTemplates[i].id}'),
        profile: documentTemplates[i].profile,
        label: documentTemplates[i].label(l),
        width: width,
        locked: locked,
        onPressed: () =>
            unawaited(shell.createDocument(template: documentTemplates[i])),
      ),
    );
  }
}

class CardShelf extends StatelessWidget {
  const CardShelf({
    super.key,
    required this.shelfKey,
    required this.count,
    required this.cardWidth,
    required this.card,
  });

  static const double _squeeze = 0.9;

  static const double _stretch = 1.8;

  final Key shelfKey;

  final int count;

  final double cardWidth;

  final Widget Function(int index, double width) card;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = BoardSpace.s + 2;
      final share = count == 0
          ? cardWidth
          : (box.maxWidth - gap * (count - 1)) / count;
      final width = share < cardWidth * _squeeze
          ? cardWidth
          : math.min(share, cardWidth * _stretch);
      return SingleChildScrollView(
        key: shelfKey,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: gap),
              card(i, width),
            ],
          ],
        ),
      );
    },
  );
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    super.key,
    required this.profile,
    required this.label,
    required this.width,
    required this.locked,
    required this.onPressed,
  });

  final double width;
  final BoardProfile profile;
  final String label;
  final bool locked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final radius = BoardRadii.of(context).card;
    final touch = type.isTouch;
    final tile = touch ? 30.0 : 24.0;
    final labelStyle = type.footnote.copyWith(
      fontWeight: FontWeight.w600,
      color: t.text,
      height: 1.2,
    );
    final twoLines = MediaQuery.textScalerOf(
      context,
    ).scale(2 * labelStyle.fontSize! * labelStyle.height!);
    final height = math.max(
      touch ? 96.0 : 84.0,
      2 * BoardSpace.m + tile + BoardSpace.xs + twoLines,
    );
    return BoardPressable(
      onPressed: onPressed,
      scale: true,
      effect: PressEffect.darken,
      shape: BoardShape.of(radius),
      semanticLabel: label,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.all(BoardSpace.m),
        decoration: BoardShape.decoration(radius: radius, color: t.chrome),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoardShape.decoration(
                    radius: tile * 0.26,
                    color: profileTint(profile, t),
                  ),
                  child: SizedBox.square(
                    dimension: tile,
                    child: Icon(
                      profileIcon(profile),
                      size: tile * 0.6,
                      color: t.onTint,
                    ),
                  ),
                ),
                const Spacer(),
                if (locked) const BoardLockBadge(),
              ],
            ),
            const Spacer(),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: labelStyle,
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: BoardSpace.s),
    child: Semantics(
      header: true,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: BoardType.of(context).title3.copyWith(
          fontWeight: FontWeight.w700,
          color: BoardTheme.of(context).text,
        ),
      ),
    ),
  );
}

class MutedLine extends StatelessWidget {
  const MutedLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: BoardType.of(
      context,
    ).subhead.copyWith(color: BoardTheme.of(context).textMuted),
  );
}
