library;

import 'package:board_core/board_core.dart';

enum TextSlot { main, start, end }

final class TextEditSession {
  const TextEditSession({
    required this.nodeId,
    required this.slot,
    required this.box,
    required this.rotation,
    required this.style,
    required this.align,
    required this.verticalAlign,
    required this.text,
    required this.isNew,
    this.selectAll = false,
    this.caretAt,
  });

  final NodeId nodeId;

  final TextSlot slot;

  final Rect2 box;

  final double rotation;

  final TextStyleSpec style;

  final HAlign align;

  final VAlign verticalAlign;

  final RichText text;

  final bool isNew;

  final bool selectAll;

  final Vec2? caretAt;

  TextEditSession withText(RichText text, {Rect2? box}) => TextEditSession(
    nodeId: nodeId,
    slot: slot,
    box: box ?? this.box,
    rotation: rotation,
    style: style,
    align: align,
    verticalAlign: verticalAlign,
    text: text,
    isNew: isNew,
    selectAll: false,
  );
}
