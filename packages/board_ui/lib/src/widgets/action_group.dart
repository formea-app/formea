library;

import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import 'alert.dart';
import 'pressable.dart';
import 'routes.dart';

Future<T?> showBoardActionGroup<T>({
  required BuildContext context,
  String? title,
  String? message,
  required List<BoardAlertAction<T>> actions,
  String? cancelLabel,
}) {
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    BoardSheetRoute<T>(
      barrierColor: BoardTheme.of(context).scrim,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      builder: (c) => themes.wrap(
        BoardActionGroup<T>(
          title: title,
          message: message,
          actions: actions,
          cancelLabel: cancelLabel,
        ),
      ),
    ),
  );
}

class BoardActionGroup<T> extends StatelessWidget {
  const BoardActionGroup({
    super.key,
    this.title,
    this.message,
    required this.actions,
    this.cancelLabel,
  });

  final String? title;

  final String? message;

  final List<BoardAlertAction<T>> actions;

  final String? cancelLabel;

  static const double maxWidth = 500;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final head = title;
    final text = message;
    final hair = BoardShape.hairlineSide(context, t.border);
    final rows = <Widget>[
      if (head != null || text != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BoardSpace.l,
            BoardSpace.m + 2,
            BoardSpace.l,
            BoardSpace.m + 2,
          ),
          child: Column(
            spacing: BoardSpace.xs,
            children: [
              if (head != null)
                Text(
                  head,
                  textAlign: TextAlign.center,
                  style: type.footnote.copyWith(
                    color: t.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (text != null)
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: type.footnote.copyWith(color: t.textMuted),
                ),
            ],
          ),
        ),
      for (final a in actions)
        _ActionRow(
          key: ValueKey('actions:${a.label}'),
          label: a.label,
          color: a.destructive ? t.danger : t.accent,
          bold: false,
          onPressed: () => Navigator.of(context).pop(a.value),
        ),
    ];
    final group = _card(context, [
      for (var i = 0; i < rows.length; i++)
        i == 0
            ? rows[i]
            : DecoratedBox(
                decoration: BoxDecoration(border: Border(top: hair)),
                child: rows[i],
              ),
    ]);
    final cancel = _card(context, [
      _ActionRow(
        key: const ValueKey('actions:cancel'),
        label: cancelLabel ?? BoardL10n.of(context).cancelLabel,
        color: t.accent,
        bold: true,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ]);
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: SafeArea(
          minimum: const EdgeInsets.all(BoardSpace.s),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: BoardSpace.s,
              children: [
                Flexible(child: SingleChildScrollView(child: group)),
                cancel,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, List<Widget> children) {
    final t = BoardTheme.of(context);
    final radius = BoardRadii.of(context).palette;
    return DecoratedBox(
      decoration: BoardShape.decoration(
        radius: radius,
        color: t.raised,
        shadows: t.floatingShadow,
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.label,
    required this.color,
    required this.bold,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final bool bold;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final type = BoardType.of(context);
    final touch = type.isTouch;
    return BoardPressable(
      onPressed: onPressed,
      effect: PressEffect.fill,
      hover: true,
      shape: BoardShape.of(0),
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(minHeight: touch ? 56 : 36),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(
          horizontal: BoardSpace.l,
          vertical: BoardSpace.s,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: (touch ? type.title3 : type.body).copyWith(
            color: color,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
