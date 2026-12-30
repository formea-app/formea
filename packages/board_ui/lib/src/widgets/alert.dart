library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import 'action_group.dart';
import 'buttons.dart';
import 'routes.dart';

class BoardAlertAction<T> {
  const BoardAlertAction({
    required this.label,
    required this.value,
    this.destructive = false,
    this.isDefault = false,
    this.isCancel = false,
    this.locked = false,
  });

  final String label;

  final T value;

  final bool destructive;

  final bool isDefault;

  final bool isCancel;

  final bool locked;
}

class BoardAlertItem {
  const BoardAlertItem({required this.label, this.value});

  final String label;

  final String? value;
}

Future<T?> showBoardAlert<T>({
  required BuildContext context,
  required String title,
  String? message,
  List<BoardAlertItem> items = const [],
  required List<BoardAlertAction<T>> actions,
}) {
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    BoardDialogRoute<T>(
      barrierColor: BoardTheme.of(context).scrim,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      dismissible: false,
      builder: (c) => themes.wrap(
        BoardAlert<T>(
          title: title,
          message: message,
          items: items,
          actions: actions,
        ),
      ),
    ),
  );
}

Future<bool> showBoardConfirm({
  required BuildContext context,
  required String title,
  String? message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final cancel = cancelLabel ?? BoardL10n.of(context).cancelLabel;
  final confirm = BoardAlertAction<bool>(
    label: confirmLabel,
    value: true,
    destructive: destructive,
    isDefault: !destructive,
  );
  final bool? result;
  if (destructive && BoardDensity.of(context).isTouch) {
    result = await showBoardActionGroup<bool>(
      context: context,
      title: title,
      message: message,
      actions: [confirm],
      cancelLabel: cancel,
    );
  } else {
    result = await showBoardAlert<bool>(
      context: context,
      title: title,
      message: message,
      actions: [
        BoardAlertAction(label: cancel, value: false, isCancel: true),
        confirm,
      ],
    );
  }
  return result ?? false;
}

class BoardAlert<T> extends StatelessWidget {
  const BoardAlert({
    super.key,
    required this.title,
    this.message,
    this.items = const [],
    required this.actions,
  });

  final String title;

  final String? message;

  final List<BoardAlertItem> items;

  final List<BoardAlertAction<T>> actions;

  static const double width = 300;

  static const double _padding = BoardSpace.xl - 4;

  bool _sideBySide(BuildContext context, double cardWidth) {
    final n = actions.length;
    final each = (cardWidth - 2 * _padding - (n - 1) * BoardSpace.s) / n;
    return n < 2 ||
        actions.every(
          (a) =>
              BoardButton.widthOf(context, a.label, locked: a.locked) <= each,
        );
  }

  void _choose(BuildContext context, BoardAlertAction<T> action) =>
      Navigator.of(context).pop(action.value);

  BoardAlertAction<T>? get _cancel {
    for (final a in actions) {
      if (a.isCancel) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final text = message;
    final cancel = _cancel;
    final media = MediaQuery.of(context);
    final room = media.size.width - media.padding.horizontal - 2 * BoardSpace.l;
    final cardWidth = room < width ? room : width;
    final stacked = actions.length > 2 || !_sideBySide(context, cardWidth);
    final ordered = [
      ...actions.where((a) => a.isCancel == !stacked),
      ...actions.where((a) => a.isCancel == stacked),
    ];
    Widget button(BoardAlertAction<T> a) => BoardButton(
      key: ValueKey('alert:${a.label}'),
      label: a.label,
      style: a.isDefault ? BoardButtonStyle.prominent : BoardButtonStyle.gray,
      destructive: a.destructive,
      locked: a.locked,
      expand: true,
      onPressed: () => _choose(context, a),
    );
    final buttons = stacked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: BoardSpace.s,
            children: [for (final a in ordered) button(a)],
          )
        : Row(
            spacing: BoardSpace.s,
            children: [for (final a in ordered) Expanded(child: button(a))],
          );
    Widget card = Container(
      width: cardWidth,
      padding: const EdgeInsets.all(_padding),
      decoration: BoardShape.decoration(
        radius: BoardRadii.dialog,
        color: t.raised,
        shadows: t.floatingShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: type.headline.copyWith(color: t.text)),
          if (text != null) ...[
            const SizedBox(height: BoardSpace.xs),
            Text(text, style: type.subhead.copyWith(color: t.textMuted)),
          ],
          if (items.isNotEmpty) ...[
            const SizedBox(height: BoardSpace.m),
            _AlertList(items),
          ],
          const SizedBox(height: BoardSpace.l + 4),
          buttons,
        ],
      ),
    );
    card = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: card,
    );
    VoidCallback? defaultAction;
    for (final a in actions) {
      if (a.isDefault) defaultAction = () => _choose(context, a);
    }
    final enter = defaultAction;
    return Actions(
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            if (cancel != null) {
              _choose(context, cancel);
            } else {
              Navigator.of(context).pop();
            }
            return null;
          },
        ),
      },
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.enter): ?enter},
        child: Focus(
          autofocus: true,
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: Center(child: SingleChildScrollView(child: card)),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertList extends StatelessWidget {
  const _AlertList(this.items);

  final List<BoardAlertItem> items;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final style = BoardType.of(context).subhead.copyWith(color: t.text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) SizedBox(height: 1, child: ColoredBox(color: t.border)),
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: BoardSpace.s),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(item.label, style: style)),
                  if (item.value case final value?) ...[
                    const SizedBox(width: BoardSpace.m),
                    Text(
                      value,
                      textAlign: TextAlign.end,
                      style: style.copyWith(
                        color: t.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
