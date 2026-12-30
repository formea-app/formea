library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../commands/tool_args.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import 'shape_search.dart';
import 'shape_thumbnail.dart';

@immutable
final class ShapeDragData {
  const ShapeDragData(this.shapeId);

  final String shapeId;

  static const Offset pointerOffset = Offset(
    BoardMetrics.thumbnail / 2,
    BoardMetrics.thumbnail / 2,
  );

  static Offset anchor(Draggable<Object> d, BuildContext c, Offset p) =>
      pointerOffset;
}

class ShapeTile extends StatefulWidget {
  const ShapeTile({
    super.key,
    required this.controller,
    required this.def,
    this.onUsed,
    this.onBeforeUse,
    this.onPicked,
    this.showName = false,
  });

  static double namedHeight(BuildContext context) {
    final style = BoardType.of(context).caption;
    final line = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    return BoardMetrics.thumbnail +
        (2 * line * (style.height ?? 1.2)).ceilToDouble();
  }

  final EditorController controller;

  final ShapeDef def;

  final VoidCallback? onUsed;

  final VoidCallback? onBeforeUse;

  final ValueChanged<ShapeDef>? onPicked;

  final bool showName;

  @override
  State<ShapeTile> createState() => _ShapeTileState();
}

const double _smallestName = 0.75;

class _ShapeTileState extends State<ShapeTile> {
  bool _hover = false;
  bool _focus = false;

  String get _id => widget.def.id;

  void _insert() {
    if (_pick()) return;
    widget.onBeforeUse?.call();
    widget.controller.run('insert.shape', _id);
    widget.onUsed?.call();
  }

  bool _pick() {
    final picked = widget.onPicked;
    if (picked == null) return false;
    widget.onBeforeUse?.call();
    picked(widget.def);
    return true;
  }

  Widget _named(BuildContext context, Widget tile, String name) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      tile,
      SizedBox(
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, box) => Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: _nameStyle(context, name, box.maxWidth),
          ),
        ),
      ),
    ],
  );

  TextStyle _nameStyle(BuildContext context, String name, double width) {
    final style = BoardType.of(
      context,
    ).caption.copyWith(color: BoardTheme.of(context).textMuted);
    final painter = TextPainter(
      text: TextSpan(
        text: name.replaceAll(' ', '\n'),
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final widest = painter.width;
    painter.dispose();
    if (widest <= width) return style;
    final factor = (width / widest).clamp(_smallestName, 1.0);
    return style.copyWith(fontSize: style.fontSize! * factor * 0.99);
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    final density = BoardDensity.of(context);
    final name = shapeLabel(l, widget.def);
    final c = widget.controller;
    final armed = c.toolId == 'shape' && c.toolArgs[ToolArgs.shape] == _id;
    const side = BoardMetrics.thumbnail;
    final thumb = ShapeThumbnail(
      def: widget.def,
      style: c.profile.style,
      side: side - 4,
      ink: Color.lerp(t.chrome, t.text, 0.82),
    );
    final tile = Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: armed ? t.selected : (_hover ? t.hover : null),
        borderRadius: BorderRadius.circular(BoardRadii.control),
        border: armed || _focus
            ? Border.all(color: t.accent, width: armed ? 1 : 2)
            : null,
      ),
      child: thumb,
    );
    final feedback = Material(
      type: MaterialType.transparency,
      child: Opacity(
        opacity: 0.85,
        child: ShapeThumbnail(
          def: widget.def,
          style: c.profile.style,
          side: side,
        ),
      ),
    );
    final data = ShapeDragData(_id);
    final interactive = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _insert,
      child: widget.showName ? _named(context, tile, name) : tile,
    );
    final draggable = widget.onPicked != null
        ? interactive
        : density.isTouch
        ? LongPressDraggable<ShapeDragData>(
            data: data,
            feedback: feedback,
            dragAnchorStrategy: ShapeDragData.anchor,
            onDragStarted: widget.onBeforeUse,
            child: interactive,
          )
        : Draggable<ShapeDragData>(
            data: data,
            feedback: feedback,
            dragAnchorStrategy: ShapeDragData.anchor,
            onDragStarted: widget.onBeforeUse,
            child: interactive,
          );
    return Semantics(
      button: true,
      label: name,
      onTap: _insert,
      excludeSemantics: true,
      child: Tooltip(
        message: name,
        excludeFromSemantics: true,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _insert();
                return null;
              },
            ),
          },
          onShowHoverHighlight: (v) => setState(() => _hover = v),
          onShowFocusHighlight: (v) => setState(() => _focus = v),
          child: draggable,
        ),
      ),
    );
  }
}
