library;

import 'package:board_io/board_io.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';

abstract interface class OutsideDropHandlers {
  void onEnter(Offset local);

  void onMove(Offset local);

  void onLeave();

  void onDrop(Offset local, OutsideContent content);
}

abstract interface class DropBridge {
  Widget wrap({required Widget child, required OutsideDropHandlers handlers});
}

final class NoDropBridge implements DropBridge {
  const NoDropBridge();

  @override
  Widget wrap({required Widget child, required OutsideDropHandlers handlers}) =>
      child;
}

class OutsideDropRegion extends StatefulWidget {
  const OutsideDropRegion({
    super.key,
    required this.bridge,
    required this.onDrop,
    required this.child,
  });

  final DropBridge bridge;

  final void Function(Offset local, OutsideContent content) onDrop;

  final Widget child;

  static void simulate(
    GlobalKey<OutsideDropRegionState> key,
    Offset local,
    OutsideContent content,
  ) => key.currentState?.onDrop(local, content);

  @override
  State<OutsideDropRegion> createState() => OutsideDropRegionState();
}

class OutsideDropRegionState extends State<OutsideDropRegion>
    implements OutsideDropHandlers {
  bool _over = false;

  @override
  void onEnter(Offset local) => setState(() => _over = true);

  @override
  void onMove(Offset local) {
    if (!_over) setState(() => _over = true);
  }

  @override
  void onLeave() => setState(() => _over = false);

  @override
  void onDrop(Offset local, OutsideContent content) {
    if (_over) setState(() => _over = false);
    widget.onDrop(local, content);
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return widget.bridge.wrap(
      handlers: this,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (_over)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: t.accent, width: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
