library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import 'pressable.dart';

class BoardTextField extends StatefulWidget {
  const BoardTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.clearButton = true,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.obscureText = false,
    this.autofillHints,
    this.trailing,
  });

  final TextEditingController? controller;

  final FocusNode? focusNode;

  final String? label;

  final String? placeholder;

  final ValueChanged<String>? onChanged;

  final ValueChanged<String>? onSubmitted;

  final bool autofocus;

  final bool enabled;

  final bool clearButton;

  final int? maxLines;

  final int? minLines;

  final TextInputType? keyboardType;

  final TextInputAction? textInputAction;

  final TextCapitalization textCapitalization;

  final List<TextInputFormatter>? inputFormatters;

  final bool obscureText;

  final Iterable<String>? autofillHints;

  final Widget? trailing;

  @override
  State<BoardTextField> createState() => _BoardTextFieldState();
}

class _BoardTextFieldState extends State<BoardTextField> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final body = type.body;
    final line = body.fontSize! * body.height!;
    final field = DecoratedBox(
      decoration: BoardShape.decoration(
        radius: BoardRadii.of(context).field,
        color: t.fill,
      ),
      child: CupertinoTextField(
        controller: _controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        enabled: widget.enabled,
        placeholder: widget.placeholder,
        placeholderStyle: body.copyWith(color: t.textFaint),
        style: body.copyWith(color: widget.enabled ? t.text : t.textMuted),
        cursorColor: t.accent,
        decoration: null,
        padding: EdgeInsets.symmetric(
          horizontal: type.isTouch ? 12 : 8,
          vertical: (metrics.field - line) / 2,
        ),
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        inputFormatters: widget.inputFormatters,
        obscureText: widget.obscureText,
        autocorrect: !widget.obscureText,
        enableSuggestions: !widget.obscureText,
        autofillHints: widget.autofillHints,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        suffix:
            widget.trailing ??
            (widget.clearButton && widget.enabled
                ? FieldClearButton(onPressed: _clear)
                : null),
        suffixMode: widget.trailing != null
            ? OverlayVisibilityMode.always
            : OverlayVisibilityMode.editing,
      ),
    );
    final label = widget.label;
    if (label == null) return field;
    return Semantics(
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: type.isTouch ? 12 : 8,
              bottom: BoardSpace.xs + 2,
            ),
            child: ExcludeSemantics(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.footnote.copyWith(color: t.textMuted),
              ),
            ),
          ),
          field,
        ],
      ),
    );
  }
}

class FieldClearButton extends StatelessWidget {
  const FieldClearButton({super.key, required this.onPressed, this.height});

  final VoidCallback onPressed;

  final double? height;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final metrics = BoardMetrics.of(context);
    final label = BoardL10n.of(context).clearTextLabel;
    return BoardPressable(
      key: const ValueKey('field:clear'),
      onPressed: onPressed,
      tooltip: label,
      semanticLabel: label,
      shape: BoardShape.of(BoardRadii.capsule),
      child: SizedBox(
        width: BoardType.of(context).isTouch
            ? metrics.field
            : metrics.field * 0.8,
        height: height ?? metrics.field,
        child: Icon(
          LucideIcons.circleX,
          size: metrics.glyph * 0.8,
          color: t.textMuted,
        ),
      ),
    );
  }
}
