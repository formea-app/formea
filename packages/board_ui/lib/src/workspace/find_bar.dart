library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';

class BoardFindBar extends StatefulWidget {
  const BoardFindBar({
    super.key,
    required this.text,
    required this.onChanged,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
    this.focusRequests = 0,
    this.current = -1,
    this.count = 0,
    this.hasQuery = false,
    this.isReading = false,
    this.skipsHandwriting = false,
    this.mayMissHandwriting = false,
    this.titleOfPage,
  });

  final String text;

  final ValueChanged<String> onChanged;

  final VoidCallback onNext, onPrevious;

  final VoidCallback onClose;

  final int focusRequests;

  final int current, count;

  final bool hasQuery;

  final bool isReading;

  final bool skipsHandwriting;

  final bool mayMissHandwriting;

  final int? titleOfPage;

  static const double _narrow = 340;

  @override
  State<BoardFindBar> createState() => _BoardFindBarState();
}

class _BoardFindBarState extends State<BoardFindBar> {
  late final TextEditingController _text = TextEditingController(
    text: widget.text,
  );
  final FocusNode _focus = FocusNode(debugLabel: 'find');

  @override
  void initState() {
    super.initState();
    if (widget.focusRequests > 0) _takeFocus();
  }

  @override
  void didUpdateWidget(BoardFindBar old) {
    super.didUpdateWidget(old);
    if (widget.text != _text.text) _text.text = widget.text;
    if (widget.focusRequests > old.focusRequests) _takeFocus();
  }

  void _takeFocus() {
    _text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _text.text.length,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        widget.onClose();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        if (_text.value.isComposingRangeValid) return KeyEventResult.ignored;
        HardwareKeyboard.instance.isShiftPressed
            ? widget.onPrevious()
            : widget.onNext();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  void _onSubmitted() => _focus.unfocus();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = BoardTheme.of(context);
      final l = BoardL10n.of(context);
      final type = BoardType.of(context);
      final metrics = BoardMetrics.of(context);
      final row = BoardDensity.of(context).minTarget;
      final any = widget.count > 0;
      final bar = GlassPanel(
        key: const ValueKey('find:bar'),
        radius: BoardRadii.capsule,
        padding: const EdgeInsetsDirectional.only(
          start: BoardSpace.m,
          end: BoardSpace.xs / 2,
        ),
        child: SizedBox(
          height: row,
          child: Row(
            children: [
              if (box.maxWidth >= BoardFindBar._narrow)
                Icon(
                  LucideIcons.search,
                  size: metrics.glyph * 0.8,
                  color: t.textMuted,
                ),
              Expanded(
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onKeyEvent: _onKey,
                  child: SizedBox(
                    height: row,
                    child: Center(
                      child: CupertinoTextField(
                        key: const ValueKey('find:field'),
                        controller: _text,
                        focusNode: _focus,
                        placeholder: l.findHint,
                        placeholderStyle: type.body.copyWith(
                          color: t.textFaint,
                        ),
                        style: type.body.copyWith(color: t.text),
                        cursorColor: t.accent,
                        decoration: null,
                        padding: EdgeInsets.symmetric(
                          horizontal: BoardSpace.s,
                          vertical:
                              ((row - type.body.fontSize! * type.body.height!) /
                                      2)
                                  .clamp(0, 99),
                        ),
                        textInputAction: TextInputAction.search,
                        onChanged: widget.onChanged,
                        onEditingComplete: _onSubmitted,
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.hasQuery)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BoardSpace.xs,
                  ),
                  child: !any && widget.isReading
                      ? Semantics(
                          label: l.findReading,
                          child: const CupertinoActivityIndicator(
                            key: ValueKey('find:reading'),
                            radius: 8,
                          ),
                        )
                      : Semantics(
                          liveRegion: true,
                          label: any && widget.current >= 0
                              ? l.findMatchOf(widget.current + 1, widget.count)
                              : l.findNone,
                          excludeSemantics: true,
                          child: Text(
                            any
                                ? '${widget.current + 1} / ${widget.count}'
                                      '${widget.isReading ? '+' : ''}'
                                : box.maxWidth < BoardFindBar._narrow
                                ? '0'
                                : l.findNone,
                            key: const ValueKey('find:count'),
                            maxLines: 1,
                            style: type.subhead.copyWith(
                              color: t.textMuted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                ),
              ChromeButton(
                key: const ValueKey('find:previous'),
                tooltip: l.findPrevious,
                icon: LucideIcons.chevronUp,
                onPressed: any ? widget.onPrevious : null,
              ),
              ChromeButton(
                key: const ValueKey('find:next'),
                tooltip: l.findNext,
                icon: LucideIcons.chevronDown,
                onPressed: any ? widget.onNext : null,
              ),
              ChromeButton(
                key: const ValueKey('find:close'),
                tooltip: l.findClose,
                icon: LucideIcons.x,
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
      );
      final nothing = !any && widget.hasQuery && !widget.isReading;
      final (String key, String line)? note = switch (widget) {
        BoardFindBar(titleOfPage: final int n) when any => (
          'find:title',
          l.findInPageTitle(n),
        ),
        BoardFindBar(skipsHandwriting: true) when nothing => (
          'find:handwriting',
          l.findSkipsHandwriting,
        ),
        BoardFindBar(mayMissHandwriting: true) when nothing => (
          'find:handwriting',
          l.findMayMissHandwriting,
        ),
        _ => null,
      };
      if (note == null) return bar;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          bar,
          Positioned(
            top: row + BoardSpace.xs,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: GlassPanel(
                  key: ValueKey(note.$1),
                  radius: BoardRadii.capsule,
                  padding: const EdgeInsets.symmetric(
                    horizontal: BoardSpace.m,
                    vertical: BoardSpace.xs,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      note.$2,
                      textAlign: TextAlign.center,
                      style: type.footnote.copyWith(color: t.textMuted),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
