library;

import 'package:flutter/cupertino.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../theme/layout.dart';
import 'buttons.dart';
import 'text_field.dart';

class BoardSearchField extends StatefulWidget {
  const BoardSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.onCancel,
    this.autofocus = false,
    this.showCancel,
  });

  final TextEditingController? controller;

  final FocusNode? focusNode;

  final String? placeholder;

  final ValueChanged<String>? onChanged;

  final ValueChanged<String>? onSubmitted;

  final VoidCallback? onCancel;

  final bool autofocus;

  final bool? showCancel;

  @override
  State<BoardSearchField> createState() => _BoardSearchFieldState();
}

class _BoardSearchFieldState extends State<BoardSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  bool _focused = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(BoardSearchField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus != _focused) setState(() => _focused = _focus.hasFocus);
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  void _cancel() {
    final hadText = _controller.text.isNotEmpty;
    _controller.clear();
    if (hadText) widget.onChanged?.call('');
    _focus.unfocus();
    widget.onCancel?.call();
  }

  bool _cancelShown(BuildContext context) =>
      widget.showCancel ??
      (BoardDensity.of(context).isTouch &&
          BoardLayout.of(MediaQuery.sizeOf(context).width) ==
              BoardLayout.compact);

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final body = type.body;
    final line = body.fontSize! * body.height!;
    final glyph = metrics.glyph * 0.8;
    final field = DecoratedBox(
      decoration: BoardShape.decoration(
        radius: BoardRadii.capsule,
        color: t.fill,
      ),
      child: CupertinoTextField(
        key: const ValueKey('search:field'),
        controller: _controller,
        focusNode: _focus,
        autofocus: widget.autofocus,
        placeholder: widget.placeholder ?? l.searchHint,
        placeholderStyle: body.copyWith(color: t.textFaint),
        style: body.copyWith(color: t.text),
        cursorColor: t.accent,
        decoration: null,
        textInputAction: TextInputAction.search,
        padding: EdgeInsets.symmetric(
          horizontal: BoardSpace.xs,
          vertical: ((metrics.search - line) / 2).clamp(0, 99),
        ),
        prefix: Padding(
          padding: EdgeInsets.only(left: type.isTouch ? 10 : 8),
          child: Icon(LucideIcons.search, size: glyph, color: t.textMuted),
        ),
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        suffix: FieldClearButton(onPressed: _clear, height: metrics.search),
        suffixMode: OverlayVisibilityMode.editing,
      ),
    );
    final cancel = _cancelShown(context) && _focused;
    return Row(
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: metrics.search),
            child: field,
          ),
        ),
        ClipRect(
          child: AnimatedSize(
            duration: BoardMotion.settle,
            curve: BoardMotion.settleCurve,
            alignment: AlignmentDirectional.centerStart,
            child: cancel
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: BoardSpace.xs,
                    ),
                    child: BoardButton(
                      key: const ValueKey('search:cancel'),
                      label: l.cancelLabel,
                      style: BoardButtonStyle.plain,
                      size: BoardButtonSize.medium,
                      onPressed: _cancel,
                    ),
                  )
                : const SizedBox(height: 0, width: 0),
          ),
        ),
      ],
    );
  }
}
