library;

import 'dart:math' as math;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../home/entry_card.dart' show profileIcon;
import '../home/tool_cards.dart';
import '../l10n/generated/app_l10n.dart';
import '../shell/command_ids.dart' show profileName;

const double welcomeMaxWidth = 420;

const double welcomeShortPage = 420;

class WelcomeToolsPage extends StatelessWidget {
  const WelcomeToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return _Page(
      picture: (height) => SizedBox(
        height: (height * 0.46).clamp(120.0, 300.0),
        child: const _ToolsCollage(),
      ),
      title: l.welcomeToolsTitle,
      children: [_Body(l.welcomeToolsBody)],
    );
  }
}

class WelcomeYoursPage extends StatelessWidget {
  const WelcomeYoursPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return _Page(
      picture: (_) => const _Hero(LucideIcons.folderHeart),
      title: l.welcomeYoursTitle,
      children: [
        _Point(LucideIcons.infinity, l.welcomeYoursUnlimited),
        _Point(LucideIcons.fileOutput, l.welcomeYoursExport),
        _Point(LucideIcons.userRoundX, l.welcomeYoursNoAccount),
      ],
    );
  }
}

class WelcomePlusPage extends StatelessWidget {
  const WelcomePlusPage({
    super.key,
    required this.title,
    required this.includesAi,
    required this.includesCloud,
  });

  final String title;

  final bool includesAi;

  final bool includesCloud;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    return _Page(
      picture: (_) => const _Hero(LucideIcons.sparkles),
      title: title,
      children: [
        if (includesAi) _Point(LucideIcons.sparkles, l.plusBenefitAi),
        if (includesCloud) _Point(LucideIcons.cloud, l.plusBenefitCloud),
        _Point(LucideIcons.layoutTemplate, l.welcomePlusTemplates),
        const SizedBox(height: BoardSpace.xs),
        Text(
          l.welcomePlusNote,
          key: const ValueKey('welcome:plusNote'),
          textAlign: TextAlign.center,
          style: BoardType.of(context).footnote.copyWith(color: t.textMuted),
        ),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.picture,
    required this.title,
    required this.children,
  });

  final Widget Function(double pageHeight) picture;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final short = box.maxHeight < welcomeShortPage;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: BoardSpace.xl),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: welcomeMaxWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    picture(box.maxHeight),
                    SizedBox(height: short ? BoardSpace.l : BoardSpace.xl),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: (short ? type.title2 : type.title1).copyWith(
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: BoardSpace.m),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: BoardType.of(
      context,
    ).callout.copyWith(color: BoardTheme.of(context).textMuted),
  );
}

class _Point extends StatelessWidget {
  const _Point(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BoardSpace.m),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoardShape.decoration(
              radius: BoardRadii.of(context).field,
              color: t.selected,
            ),
            child: SizedBox.square(
              dimension: 36,
              child: Icon(icon, size: 18, color: t.accent),
            ),
          ),
          const SizedBox(width: BoardSpace.m),
          Expanded(
            child: Text(
              text,
              style: BoardType.of(
                context,
              ).callout.copyWith(color: t.text, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return Center(
      child: DecoratedBox(
        decoration: BoardShape.decoration(
          radius: BoardRadii.of(context).card,
          color: t.selected,
        ),
        child: SizedBox.square(
          dimension: 72,
          child: Icon(icon, size: 34, color: t.accent),
        ),
      ),
    );
  }
}

class _ToolsCollage extends StatelessWidget {
  const _ToolsCollage();

  @override
  Widget build(BuildContext context) {
    final board = BoardL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    Widget tile(int i) {
      final profile = homeTools[i];
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ToolPaper(profile: profile)),
            const SizedBox(height: BoardSpace.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(profileIcon(profile), size: 14, color: t.accent),
                const SizedBox(width: BoardSpace.xs),
                Flexible(
                  child: Text(
                    profileName(board, profile),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.footnote.copyWith(
                      color: t.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget row(int first) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile(first),
          const SizedBox(width: BoardSpace.m),
          tile(first + 1),
        ],
      ),
    );
    return Center(
      child: LayoutBuilder(
        builder: (context, box) => SizedBox(
          width: math.min(box.maxWidth, box.maxHeight * 1.35),
          child: Column(
            children: [
              row(0),
              const SizedBox(height: BoardSpace.m),
              row(2),
            ],
          ),
        ),
      ),
    );
  }
}
