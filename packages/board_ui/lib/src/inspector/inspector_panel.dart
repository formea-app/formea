library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_button.dart';
import '../commands/page_commands.dart';
import '../context/selection_style.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/segmented.dart';
import '../widgets/sheet.dart';
import 'arrange_tab.dart';
import 'page_settings.dart';
import 'style_tab.dart';
import 'text_tab.dart';

enum InspectorTab { style, text, arrange }

class InspectorPanel extends StatefulWidget {
  const InspectorPanel({super.key, required this.controller, this.onClose});

  final EditorController controller;

  final VoidCallback? onClose;

  @override
  State<InspectorPanel> createState() => _InspectorPanelState();
}

class _InspectorPanelState extends State<InspectorPanel> {
  InspectorTab _tab = InspectorTab.style;

  @override
  void initState() {
    super.initState();
    ensurePageCommands(widget.controller);
  }

  @override
  void didUpdateWidget(InspectorPanel old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      ensurePageCommands(widget.controller);
    }
  }

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: widget.controller,
    flags:
        EditorChange.selection |
        EditorChange.document |
        EditorChange.page |
        EditorChange.settings,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      if (c.selection.isEmpty) {
        return _Frame(
          title: l.pageSettingsTitle,
          onClose: widget.onClose,
          body: PageSettings(controller: c),
        );
      }
      if (c.movableSelection.isEmpty) {
        return _Frame(
          title: l.inspectorTitle,
          onClose: widget.onClose,
          body: _LockedHint(controller: c),
        );
      }
      final style = SelectionStyle.of(c);
      final tabs = [
        InspectorTab.style,
        if (style.text) InspectorTab.text,
        InspectorTab.arrange,
      ];
      final tab = tabs.contains(_tab) ? _tab : InspectorTab.style;
      String name(InspectorTab t) => switch (t) {
        InspectorTab.style => l.tabStyle,
        InspectorTab.text => l.tabText,
        InspectorTab.arrange => l.tabArrange,
      };
      return _Frame(
        title: l.inspectorTitle,
        onClose: widget.onClose,
        header: BoardSegmented<InspectorTab>(
          key: const ValueKey('inspector:tabs'),
          semanticLabel: l.inspectorTitle,
          selected: tab,
          segments: [for (final t in tabs) Segment(t, name(t))],
          onChanged: (t) => setState(() => _tab = t),
        ),
        body: KeyedSubtree(
          key: ValueKey('inspector:${tab.name}'),
          child: switch (tab) {
            InspectorTab.style => StyleTab(controller: c),
            InspectorTab.text => TextTab(controller: c),
            InspectorTab.arrange => ArrangeTab(controller: c),
          },
        ),
      );
    },
  );
}

class _Frame extends StatelessWidget {
  const _Frame({
    required this.title,
    required this.body,
    this.header,
    this.onClose,
  });

  final String title;
  final Widget? header;
  final Widget body;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BoardSheetHeader(title: title, onClose: onClose),
      if (header != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BoardSpace.l,
            BoardSpace.xs,
            BoardSpace.l,
            0,
          ),
          child: header,
        ),
      Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            BoardSpace.l,
            0,
            BoardSpace.l,
            BoardSpace.l,
          ),
          child: FocusTraversalGroup(child: body),
        ),
      ),
    ],
  );
}

class _LockedHint extends StatelessWidget {
  const _LockedHint({required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: BoardSpace.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6, right: BoardSpace.s),
            child: Icon(LucideIcons.lock, size: 16, color: t.textMuted),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l.lockedSelectionHint,
                style: BoardType.of(
                  context,
                ).subhead.copyWith(color: t.textMuted),
              ),
            ),
          ),
          CommandButton(controller: controller, id: 'arrange.lock'),
        ],
      ),
    );
  }
}
