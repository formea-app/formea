library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../theme/layout.dart';
import 'grouped_list.dart';
import 'popover.dart';
import 'routes.dart';
import 'sheet_parts.dart';

export 'routes.dart' show BoardDialogRoute, BoardSheetRoute;
export 'sheet_parts.dart'
    show BoardDialogCard, BoardSheetDragArea, BoardSheetHeader;

enum BoardSheetSize { content, detents }

enum BoardSheetPresentation { adaptive, sheet, dialog }

Future<T?> showBoardSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  BoardSheetSize size = BoardSheetSize.detents,
  bool startFull = false,
  ValueChanged<double>? onHeight,
  BoardSheetPresentation presentation = BoardSheetPresentation.adaptive,
  double contentMaxFraction = BoardSheet.defaultContentMaxFraction,
}) {
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final asDialog = switch (presentation) {
    BoardSheetPresentation.sheet => false,
    BoardSheetPresentation.dialog => true,
    BoardSheetPresentation.adaptive =>
      !BoardDensity.of(context).isTouch ||
          MediaQuery.sizeOf(context).width >= BoardLayout.mediumMin,
  };
  final barrierLabel = MaterialLocalizations.of(
    context,
  ).modalBarrierDismissLabel;
  final scrim = BoardTheme.of(context).scrim;
  final Future<T?> future = navigator.push(
    asDialog
        ? BoardDialogRoute<T>(
            barrierColor: scrim,
            barrierLabel: barrierLabel,
            builder: (c) => themes.wrap(
              BoardDialogCard(
                fixedHeight: size == BoardSheetSize.detents,
                child: Builder(builder: builder),
              ),
            ),
          )
        : BoardSheetRoute<T>(
            barrierColor: scrim,
            barrierLabel: barrierLabel,
            builder: (c) => themes.wrap(
              BoardSheet(
                size: size,
                startFull: startFull,
                onHeight: onHeight,
                contentMaxFraction: contentMaxFraction,
                onClose: () => closeRouteOf(c),
                child: Builder(builder: builder),
              ),
            ),
          ),
  );
  if (onHeight != null) {
    future.whenComplete(() => onHeight(0)).ignore();
  }
  return future;
}

class BoardSheet extends StatefulWidget {
  const BoardSheet({
    super.key,
    required this.child,
    required this.onClose,
    this.size = BoardSheetSize.detents,
    this.startFull = false,
    this.onHeight,
    this.contentMaxFraction = defaultContentMaxFraction,
  });

  static const double defaultContentMaxFraction = 0.85;

  final Widget child;

  final VoidCallback onClose;

  final BoardSheetSize size;

  final bool startFull;

  final ValueChanged<double>? onHeight;

  final double contentMaxFraction;

  @override
  State<BoardSheet> createState() => _BoardSheetState();
}

const double _topGap = 8;

const double _flick = 700;

class _BoardSheetState extends State<BoardSheet> implements SheetDragTarget {
  late bool _full = widget.startFull;

  double _drag = 0;
  bool _dragging = false;
  bool _closing = false;
  double _available = 0;
  double _reported = -1;
  final GlobalKey _cardKey = GlobalKey(debugLabel: 'sheet card');

  bool get _detents => widget.size == BoardSheetSize.detents;

  double _restHeight() => _full ? _available : _available / 2;

  @override
  void dragBy(double dy) {
    if (_closing) return;
    setState(() {
      _dragging = true;
      _drag += dy;
    });
  }

  @override
  void dragEnd(double velocity) {
    if (_closing) return;
    var close = false;
    var full = _full;
    if (!_detents) {
      final box = _cardKey.currentContext?.findRenderObject();
      final height = box is RenderBox && box.hasSize ? box.size.height : 0.0;
      close = _drag > height / 3 || velocity > _flick;
    } else if (velocity > _flick) {
      if (_full) {
        full = false;
      } else {
        close = true;
      }
    } else if (velocity < -_flick) {
      full = true;
    } else {
      final height = _restHeight() - _drag;
      if (height < _available / 3) {
        close = true;
      } else {
        full = height > _available * 0.75;
      }
    }
    setState(() {
      _dragging = false;
      _full = full;
      if (close) {
        _closing = true;
      } else {
        _drag = 0;
      }
    });
    if (close) widget.onClose();
  }

  void _toggle() => setState(() => _full = !_full);

  void _report(double covered) {
    final cb = widget.onHeight;
    if (cb == null || (covered - _reported).abs() < 0.5) return;
    _reported = covered;
    cb(covered);
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _available = math.max(
            0.0,
            constraints.maxHeight - media.padding.top - _topGap,
          );
          final grabber = SheetGrabber(
            label: l.sheetHandleLabel,
            onTap: _detents ? _toggle : null,
            onSemanticTap: _detents ? _toggle : widget.onClose,
            target: this,
          );
          final decoration = ShapeDecoration(
            color: t.raised,
            shape: BoardShape.top(BoardRadii.sheet),
            shadows: t.floatingShadow,
          );
          final duration = _dragging ? Duration.zero : BoardMotion.settle;
          final shift = Matrix4.translationValues(0, math.max(0.0, _drag), 0);
          final Widget card;
          final double covered;
          if (_detents) {
            final rest = _restHeight();
            final height = (rest - math.min(0.0, _drag)).clamp(0.0, _available);
            covered = rest;
            card = AnimatedContainer(
              key: _cardKey,
              duration: duration,
              curve: BoardMotion.settleCurve,
              height: height,
              decoration: decoration,
              clipBehavior: Clip.antiAlias,
              transform: shift,
              padding: EdgeInsets.only(bottom: media.padding.bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  grabber,
                  Expanded(child: RaisedSurface(child: widget.child)),
                ],
              ),
            );
          } else {
            covered = -1;
            card = AnimatedContainer(
              key: _cardKey,
              duration: duration,
              curve: BoardMotion.settleCurve,
              constraints: BoxConstraints(
                maxHeight: _available * widget.contentMaxFraction,
              ),
              decoration: decoration,
              clipBehavior: Clip.antiAlias,
              transform: shift,
              padding: EdgeInsets.only(bottom: media.padding.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  grabber,
                  Flexible(child: RaisedSurface(child: widget.child)),
                ],
              ),
            );
          }
          if (!_dragging && !_closing) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              if (covered >= 0) {
                _report(covered);
              } else {
                final box = _cardKey.currentContext?.findRenderObject();
                if (box is RenderBox && box.hasSize) {
                  _report(box.size.height);
                }
              }
            });
          }
          return SheetDragScope(
            target: this,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Material(type: MaterialType.transparency, child: card),
            ),
          );
        },
      ),
    );
  }
}
