library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';
import 'buttons.dart';
import 'glass.dart';

enum NoticeOutcome { action, timedOut, dismissed }

Future<NoticeOutcome> showBoardNotice(
  BuildContext context, {
  required String message,
  IconData? icon,
  String? actionLabel,
  Duration duration = BoardMotion.notice,
}) => BoardNoticeHost.of(context).show(
  message: message,
  icon: icon,
  actionLabel: actionLabel,
  duration: duration,
);

class BoardNoticeHost extends StatefulWidget {
  const BoardNoticeHost({
    super.key,
    required this.child,
    this.top,
    this.blur = false,
  });

  final Widget child;

  final double? top;

  final bool blur;

  static BoardNoticeHostState of(BuildContext context) {
    final state = context.findAncestorStateOfType<BoardNoticeHostState>();
    if (state == null) {
      throw FlutterError('showBoardNotice() needs a BoardNoticeHost above.');
    }
    return state;
  }

  @override
  State<BoardNoticeHost> createState() => BoardNoticeHostState();
}

class _Notice {
  _Notice(this.message, this.icon, this.actionLabel, this.duration);

  final String message;
  final IconData? icon;
  final String? actionLabel;
  final Duration duration;
  final Completer<NoticeOutcome> done = Completer();
}

class BoardNoticeHostState extends State<BoardNoticeHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown;
  _Notice? _current;
  Timer? _timer;
  double _drag = 0;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _shown = AnimationController(
      vsync: this,
      duration: BoardMotion.settle,
      reverseDuration: BoardMotion.pressOut,
    );
  }

  Future<NoticeOutcome> show({
    required String message,
    IconData? icon,
    String? actionLabel,
    Duration duration = BoardMotion.notice,
  }) {
    _end(NoticeOutcome.dismissed);
    final notice = _Notice(message, icon, actionLabel, duration);
    setState(() {
      _current = notice;
      _drag = 0;
      _dragging = false;
    });
    _shown.forward(from: 0);
    _arm();
    return notice.done.future;
  }

  void _arm() {
    _timer?.cancel();
    final notice = _current;
    if (notice == null) return;
    _timer = Timer(notice.duration, () => _close(NoticeOutcome.timedOut));
  }

  void _end(NoticeOutcome outcome) {
    _timer?.cancel();
    final notice = _current;
    if (notice != null && !notice.done.isCompleted) {
      notice.done.complete(outcome);
    }
  }

  void _close(NoticeOutcome outcome) {
    final notice = _current;
    if (notice == null) return;
    _end(outcome);
    unawaited(
      _shown.reverse().then((_) {
        if (mounted && _current == notice) setState(() => _current = null);
      }),
    );
  }

  void _dragUpdate(DragUpdateDetails d) {
    _timer?.cancel();
    setState(() {
      _dragging = true;
      _drag += d.delta.dy;
    });
  }

  void _dragEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (_drag < -24 || v < -300) {
      _close(NoticeOutcome.dismissed);
      return;
    }
    setState(() {
      _dragging = false;
      _drag = 0;
    });
    _arm();
  }

  @override
  void dispose() {
    _end(NoticeOutcome.dismissed);
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notice = _current;
    final media = MediaQuery.of(context);
    final top =
        widget.top ??
        media.padding.top +
            BoardSpace.s +
            BoardMetrics.touch.bar +
            BoardSpace.s;
    final offset = _drag <= 0 ? _drag : math.sqrt(_drag) * 3;
    return Stack(
      children: [
        widget.child,
        if (notice != null)
          Positioned(
            top: top,
            left: BoardSpace.l,
            right: BoardSpace.l,
            child: Align(
              alignment: Alignment.topCenter,
              child: FadeTransition(
                opacity: _shown,
                child: SlideTransition(
                  position:
                      Tween(
                        begin: const Offset(0, -1.6),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _shown,
                          curve: BoardMotion.settleCurve,
                        ),
                      ),
                  child: AnimatedContainer(
                    duration: _dragging ? Duration.zero : BoardMotion.settle,
                    curve: BoardMotion.settleCurve,
                    transform: Matrix4.translationValues(0, offset, 0),
                    child: GestureDetector(
                      onVerticalDragUpdate: _dragUpdate,
                      onVerticalDragEnd: _dragEnd,
                      child: BoardNotice(
                        key: const ValueKey('notice'),
                        message: notice.message,
                        icon: notice.icon,
                        actionLabel: notice.actionLabel,
                        blur: widget.blur,
                        onAction: () => _close(NoticeOutcome.action),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class BoardNotice extends StatelessWidget {
  const BoardNotice({
    super.key,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.blur = false,
  });

  final String message;

  final IconData? icon;

  final String? actionLabel;

  final VoidCallback? onAction;

  final bool blur;

  static const double maxWidth = 520;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final glyph = icon;
    final action = actionLabel;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        minHeight: BoardMetrics.of(context).bar,
      ),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: GlassPanel(
          radius: BoardRadii.capsule,
          blur: blur,
          padding: EdgeInsets.only(
            left: glyph == null ? BoardSpace.l + 4 : BoardSpace.l,
            right: action == null ? BoardSpace.l + 4 : BoardSpace.xs,
            top: BoardSpace.xs,
            bottom: BoardSpace.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[
                Icon(glyph, size: type.isTouch ? 20 : 15, color: t.text),
                const SizedBox(width: BoardSpace.s + 2),
              ],
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: BoardSpace.s),
                  child: Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.control.copyWith(
                      color: t.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              if (action != null) ...[
                const SizedBox(width: BoardSpace.xs),
                BoardButton(
                  key: const ValueKey('notice:action'),
                  label: action,
                  style: BoardButtonStyle.plain,
                  size: BoardButtonSize.small,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
