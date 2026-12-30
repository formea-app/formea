library;

import 'dart:async';
import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';

import '../l10n/generated/app_l10n.dart';
import '../shell/command_ids.dart';
import '../shell/shell_controller.dart';
import 'entry_card.dart' show profileIcon;
import 'illustration.dart';

const List<BoardProfile> homeTools = [
  BoardProfile.notebook,
  BoardProfile.board,
  BoardProfile.diagram,
  BoardProfile.sketch,
];

class ToolCards extends StatelessWidget {
  const ToolCards({
    super.key,
    required this.shell,
    required this.width,
    this.compact = false,
  });

  static const double rowMinWidth = 560;

  final ShellController shell;

  final double width;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final board = BoardL10n.of(context);
    final type = BoardType.of(context);
    final inRow = width >= rowMinWidth;
    const gap = BoardSpace.m;
    final columns = inRow ? 4 : 2;
    final cardWidth = math.max(0.0, (width - (columns - 1) * gap) / columns);
    final inner = math.max(0.0, cardWidth - 2 * ToolCard.padding);
    final tools = <(BoardProfile, String, VoidCallback)>[
      for (final profile in homeTools)
        (
          profile,
          switch (profile) {
            BoardProfile.notebook => l.homeNotebookHint,
            BoardProfile.board => l.homeBoardHint,
            BoardProfile.diagram => l.homeDiagramHint,
            BoardProfile.sketch => l.homeSketchHint,
          },
          profile == BoardProfile.notebook
              ? () => unawaited(shell.newNotebook())
              : () => unawaited(shell.createDocument(profile: profile)),
        ),
    ];
    if (compact) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tools.length; i++) ...[
              if (i > 0) const SizedBox(width: BoardSpace.s),
              Expanded(
                child: ToolTile(
                  profile: tools[i].$1,
                  name: profileName(board, tools[i].$1),
                  onTap: tools[i].$3,
                ),
              ),
            ],
          ],
        ),
      );
    }
    final hintStyle = ToolCard.hintStyle(context);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var lines = 1;
    for (final (_, hint, _) in tools) {
      lines = math.max(
        lines,
        _lineCount(hint, hintStyle, inner, scaler, direction),
      );
    }
    final hintLines = math.min(lines, ToolCard.maxHintLines);
    final pictureHeight = (inner * (inRow ? 0.58 : 0.62)).clamp(
      type.isTouch ? 64.0 : 56.0,
      inner > 300 ? 184.0 : 140.0,
    );
    final cards = [
      for (final (profile, hint, onTap) in tools)
        ToolCard(
          profile: profile,
          name: profileName(board, profile),
          hint: hint,
          hintLines: hintLines,
          pictureHeight: pictureHeight,
          onTap: onTap,
        ),
    ];
    Widget line(List<Widget> row) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < row.length; i++) ...[
          if (i > 0) const SizedBox(width: gap),
          Expanded(child: row[i]),
        ],
      ],
    );
    if (inRow) return line(cards);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        line(cards.sublist(0, 2)),
        const SizedBox(height: gap),
        line(cards.sublist(2)),
      ],
    );
  }
}

int _lineCount(
  String text,
  TextStyle style,
  double width,
  TextScaler scaler,
  TextDirection direction,
) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textScaler: scaler,
  )..layout(maxWidth: math.max(1.0, width));
  final lines = painter.computeLineMetrics().length;
  painter.dispose();
  return math.max(1, lines);
}

class ToolCard extends StatelessWidget {
  const ToolCard({
    super.key,
    required this.profile,
    required this.name,
    required this.hint,
    required this.hintLines,
    required this.pictureHeight,
    required this.onTap,
  });

  static const double padding = BoardSpace.m;

  static const int maxHintLines = 2;

  static TextStyle hintStyle(BuildContext context) => BoardType.of(
    context,
  ).footnote.copyWith(color: BoardTheme.of(context).textMuted);

  final BoardProfile profile;

  final String name;

  final String hint;

  final int hintLines;

  final double pictureHeight;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final radius = BoardRadii.of(context).card;
    final style = hintStyle(context);
    final painter = TextPainter(
      text: TextSpan(text: hint, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final lineHeight = painter.preferredLineHeight;
    painter.dispose();
    return BoardPressable(
      key: ValueKey('home:new:${profile.id}'),
      onPressed: onTap,
      scale: true,
      effect: PressEffect.darken,
      shape: BoardShape.of(radius),
      semanticLabel: name,
      child: DecoratedBox(
        decoration: BoardShape.decoration(radius: radius, color: t.chrome),
        child: Padding(
          padding: const EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: pictureHeight,
                child: ToolPaper(profile: profile),
              ),
              const SizedBox(height: BoardSpace.s + 2),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.headline.copyWith(color: t.text),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: lineHeight * hintLines + 2,
                child: Text(
                  hint,
                  maxLines: hintLines,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.profile,
    required this.name,
    required this.onTap,
  });

  final BoardProfile profile;

  final String name;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final radius = BoardRadii.of(context).field;
    return BoardPressable(
      key: ValueKey('home:new:${profile.id}'),
      onPressed: onTap,
      scale: true,
      effect: PressEffect.darken,
      shape: BoardShape.of(radius),
      semanticLabel: name,
      child: DecoratedBox(
        decoration: BoardShape.decoration(radius: radius, color: t.chrome),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BoardSpace.xs,
            vertical: BoardSpace.s + 2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(profileIcon(profile), size: 22, color: t.accent),
              const SizedBox(height: BoardSpace.xs + 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  maxLines: 1,
                  style: type.footnote.copyWith(
                    color: t.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ToolPaper extends StatelessWidget {
  const ToolPaper({super.key, required this.profile});

  final BoardProfile profile;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoardShape.decoration(
      radius: BoardRadii.of(context).field,
      color: const Color(0xFFFFFFFF),
      side: BoardShape.hairlineSide(context, BoardTheme.of(context).border),
    ),
    padding: const EdgeInsets.all(BoardSpace.s),
    child: ProfileIllustration(profile: profile),
  );
}
