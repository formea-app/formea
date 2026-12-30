library;

import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/cupertino.dart'
    show CupertinoLocalizations, cupertinoTextSelectionHandleControls;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart'
    show
        AdaptiveTextSelectionToolbar,
        MaterialLocalizations,
        TextMagnifier,
        materialTextSelectionHandleControls;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../render/convert.dart';
import '../render/view_transform.dart';
import 'board_view_theme.dart';
import 'rich_text_edit.dart';

const double textCaretWidthPx = 1.5;

const double _caretGap = 1;

class TextEditOverlay extends StatefulWidget {
  const TextEditOverlay({
    super.key,
    required this.controller,
    required this.session,
    required this.view,
    required this.focusNode,
    this.theme = BoardViewTheme.standard,
    this.onFieldPointer,
  });

  final EditorController controller;

  final ValueListenable<TextEditSession?> session;

  final ValueListenable<ViewTransform> view;

  final FocusNode focusNode;

  final BoardViewTheme theme;

  final ValueChanged<int>? onFieldPointer;

  @override
  State<TextEditOverlay> createState() => _TextEditOverlayState();
}

class _TextEditOverlayState extends State<TextEditOverlay>
    implements TextSelectionGestureDetectorBuilderDelegate {
  BoardTextEditingController? _text;
  (NodeId, TextSlot)? _target;
  TextEditSession? _session;
  bool _ready = false;
  bool _showHandles = false;
  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    _onSession();
    _ready = true;
  }

  @override
  void didUpdateWidget(TextEditOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.session, widget.session)) {
      oldWidget.session.removeListener(_onSession);
      widget.session.addListener(_onSession);
      _onSession();
    }
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSession);
    _text?.dispose();
    super.dispose();
  }

  void _onSession() {
    final s = widget.session.value;
    if (s == null) {
      if (_session != null) _update(() => _session = _target = null);
      return;
    }
    final (base, sections) = _styleOf(s);
    final target = (s.nodeId, s.slot);
    var text = _text;
    if (text == null) {
      text = _text = BoardTextEditingController(rich: s.text, base: base);
      text.addListener(_onValue);
    }
    text
      ..base = base
      ..sections = sections;
    if (target != _target) {
      _target = target;
      final length = s.text.plainText.length;
      text.reset(
        s.text,
        selection: s.selectAll
            ? TextSelection(baseOffset: 0, extentOffset: length)
            : TextSelection.collapsed(offset: length),
      );
    } else if (s.text != text.rich) {
      text.reset(s.text);
    }
    _update(() => _session = s);
  }

  void _update(VoidCallback change) {
    if (_ready) {
      setState(change);
    } else {
      change();
    }
  }

  (TextStyleSpec, List<SectionStyle>) _styleOf(TextEditSession s) {
    final c = widget.controller;
    final n = c.document.node(s.nodeId);
    if (n is ShapeNode) {
      final layout = c.scene.textLayout(n);
      if (layout != null) return (s.style, layout.request.sectionStyles);
    }
    return (s.style, const <SectionStyle>[]);
  }

  void _onValue() {
    final text = _text;
    if (text == null || _session == null) return;
    final plain = text.value.text;
    if (plain == text.rich.plainText) return;
    widget.controller.updateTextEdit(text.edit(plain));
  }

  @override
  Widget build(BuildContext context) {
    final s = _session;
    final text = _text;
    if (s == null || text == null) return const SizedBox.shrink();
    final unbounded =
        widget.controller.document.node(s.nodeId) is ConnectorNode;
    final field = ListenableBuilder(
      listenable: Listenable.merge([widget.view, widget.focusNode]),
      builder: (context, _) =>
          _place(s, text, widget.view.value, unbounded: unbounded),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [Positioned(left: 0, top: 0, child: field)],
    );
  }

  Widget _place(
    TextEditSession s,
    BoardTextEditingController text,
    ViewTransform v, {
    required bool unbounded,
  }) {
    final w = s.box.width, h = s.box.height;
    final caretWidth = textCaretWidthPx / v.zoom;
    final touch = widget.controller.touchDensity;
    final ay = switch (s.verticalAlign) {
      VAlign.top => -1.0,
      VAlign.middle => 0.0,
      VAlign.bottom => 1.0,
    };
    final editable = EditableText(
      key: editableTextKey,
      controller: text,
      focusNode: widget.focusNode,
      style: flutterTextStyle(text.base),
      strutStyle: StrutStyle.disabled,
      textAlign: switch (s.align) {
        HAlign.left => TextAlign.left,
        HAlign.center => TextAlign.center,
        HAlign.right => TextAlign.right,
        HAlign.justify => TextAlign.justify,
      },
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
      textHeightBehavior: boardTextHeightBehavior,
      maxLines: null,
      forceLine: !unbounded,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      autocorrect: false,
      enableSuggestions: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      cursorColor: widget.theme.accent,
      backgroundCursorColor: const ui.Color(0xFF9E9E9E),
      cursorWidth: caretWidth,
      selectionColor: widget.theme.textSelection,
      rendererIgnoresPointer: true,
      clipBehavior: Clip.none,
      scrollPadding: EdgeInsets.zero,
      onTapOutside: _ignoreTapOutside,
      stylusHandwritingEnabled: true,
      selectionControls: touch ? _touchControls : null,
      showSelectionHandles: touch && _showHandles,
      onSelectionChanged: touch ? _onSelectionChanged : null,
      contextMenuBuilder: touch ? _contextMenu : null,
      magnifierConfiguration: touch
          ? TextMagnifier.adaptiveMagnifierConfiguration
          : TextMagnifierConfiguration.disabled,
    );
    final child = OverflowBox(
      alignment: Alignment(unbounded ? 0 : -1, ay),
      minWidth: unbounded ? 0 : w + _caretGap + caretWidth,
      maxWidth: unbounded ? double.infinity : w + _caretGap + caretWidth,
      minHeight: 0,
      maxHeight: double.infinity,
      child: Listener(
        onPointerDown: (e) => widget.onFieldPointer?.call(e.pointer),
        child: MouseRegion(
          cursor: SystemMouseCursors.text,
          child: _gestures.buildGestureDetector(
            behavior: HitTestBehavior.translucent,
            child: Semantics(enabled: true, child: editable),
          ),
        ),
      ),
    );
    return Transform(
      transform: Matrix4.fromFloat64List(
        toMatrix4Storage(textEditTransform(s, v)),
      ),
      child: SizedBox(width: w, height: h, child: child),
    );
  }

  static bool get _apple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  static TextSelectionControls get _touchControls => _apple
      ? cupertinoTextSelectionHandleControls
      : materialTextSelectionHandleControls;

  void _onSelectionChanged(TextSelection selection, SelectionChangedCause? c) {
    var show =
        _gestures.shouldShowSelectionToolbar &&
        _gestures.shouldShowSelectionHandles &&
        c != SelectionChangedCause.keyboard;
    if (show &&
        c != SelectionChangedCause.longPress &&
        c != SelectionChangedCause.stylusHandwriting) {
      show = (_text?.text ?? '').isNotEmpty;
    }
    if (show != _showHandles) setState(() => _showHandles = show);
  }

  static Widget _contextMenu(BuildContext context, EditableTextState state) {
    if (SystemContextMenu.isSupportedByField(state)) {
      return SystemContextMenu.editableText(editableTextState: state);
    }
    final localized = _apple
        ? Localizations.of<CupertinoLocalizations>(
                context,
                CupertinoLocalizations,
              ) !=
              null
        : Localizations.of<MaterialLocalizations>(
                context,
                MaterialLocalizations,
              ) !=
              null;
    if (!localized) return const SizedBox.shrink();
    return AdaptiveTextSelectionToolbar.editableText(editableTextState: state);
  }

  static void _ignoreTapOutside(PointerDownEvent _) {}
}

Affine2 textEditTransform(TextEditSession session, ViewTransform view) {
  final (cs, sn) = cosSinDegrees(session.rotation);
  final z = view.zoom;
  final c = session.box.center;
  final hw = session.box.width / 2, hh = session.box.height / 2;
  return Affine2(
    z * cs,
    z * sn,
    -z * sn,
    z * cs,
    z * (c.x - view.origin.x - cs * hw + sn * hh),
    z * (c.y - view.origin.y - sn * hw - cs * hh),
  );
}
