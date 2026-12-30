library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_button.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../notebook/add_page_sheet.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';
import '../widgets/popover.dart';
import '../widgets/segmented.dart';
import 'top_bar_parts.dart';

class ProfileSwitch extends StatelessWidget {
  const ProfileSwitch({
    super.key,
    required this.controller,
    this.compact = true,
    this.asList = false,
    this.sheetContext,
  });

  final EditorController controller;

  final bool compact;

  final bool asList;

  final BuildContext? sheetContext;

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: controller,
    flags: EditorChange.settings,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      final segments = [
        Segment(BoardProfile.board, l.profileBoard),
        Segment(BoardProfile.diagram, l.profileDiagram),
        Segment(BoardProfile.sketch, l.profileSketch),
        Segment(BoardProfile.notebook, l.profileNotebook),
      ];
      void pick(BoardProfile p) {
        if (p == c.profile.id) return;
        c.setProfile(p);
        final page = c.document.node(c.pageId);
        if (p != BoardProfile.notebook ||
            page is! PageNode ||
            page.paperSize != null) {
          return;
        }
        final at = sheetContext ?? context;
        if (asList) closeRouteOf(context);
        unawaited(
          showAddPageSheet(
            at,
            c,
            mode: AddPageMode.changePaper,
            anchor: anchorRectOf(at),
          ),
        );
      }

      if (asList) {
        return Semantics(
          key: const ValueKey('profile:switch'),
          container: true,
          label: l.profileLabel,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: menuRowsWithSeparators([
              for (final s in segments)
                Semantics(
                  selected: s.value == c.profile.id,
                  inMutuallyExclusiveGroup: true,
                  child: MenuRow(
                    key: ValueKey('profile:${s.value.name}'),
                    label: s.label,
                    checked: s.value == c.profile.id,
                    onTap: () => pick(s.value),
                  ),
                ),
            ]),
          ),
        );
      }
      return BoardSegmented<BoardProfile>(
        key: const ValueKey('profile:switch'),
        compact: compact,
        semanticLabel: l.profileLabel,
        selected: c.profile.id,
        segments: segments,
        onChanged: pick,
      );
    },
  );
}

const List<String?> touchPageMenuIds = [
  'page.previous',
  'page.next',
  'page.add',
  'page.delete',
  null,
  'layer.add',
];

const double profileInBarMinTouch = 1000;

const double profileInBarMinMouse = 860;

const double profileSheetExtra = 100;

const double profilePaperExtra = 100;

const double redoInBarMin = 375;

const double insertInBarMin = 375;

class WorkspaceTopBar extends StatelessWidget {
  const WorkspaceTopBar({
    super.key,
    required this.controller,
    required this.compact,
    required this.libraryOpen,
    required this.inspectorOpen,
    required this.onToggleLibrary,
    required this.onToggleInspector,
    this.leading,
    this.title,
    this.titleText,
    this.actions = const [],
    this.extraActionsWidth = 0,
    this.medium = false,
    this.onInsert,
    this.onPageSettings,
    this.onAddPage,
    this.onPages,
  });

  final EditorController controller;

  final bool compact;

  final bool medium;

  final bool libraryOpen;

  final bool inspectorOpen;

  final VoidCallback onToggleLibrary;

  final VoidCallback onToggleInspector;

  final void Function(BuildContext buttonContext)? onInsert;

  final VoidCallback? onPageSettings;

  final void Function(BuildContext anchorContext)? onAddPage;

  final void Function(BuildContext anchorContext)? onPages;

  final Widget? leading;

  final Widget? title;

  final String Function()? titleText;

  final List<Widget> actions;

  final double extraActionsWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => EditorValue<(bool, String?)>(
      controller: controller,
      read: (c) => (c.strip != null, titleText?.call()),
      builder: (context, v) =>
          _row(context, box.maxWidth, onSheet: v.$1, name: v.$2),
    ),
  );

  bool _titleFits(BuildContext context, double width, String name) {
    final target = BoardDensity.of(context).minTarget;
    final painter = TextPainter(
      text: TextSpan(
        text: name,
        style: DefaultTextStyle.of(
          context,
        ).style.merge(TitleCapsule.styleOf(context, compact: true)),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final needed = painter.width;
    painter.dispose();
    final buttons = leading == null ? 5 : 6;
    final gaps = (leading == null ? 1 : 2) * BoardSpace.s;
    const paddings = 5 * BoardSpace.xs;
    return needed + 1 <= width - buttons * target - gaps - paddings;
  }

  Widget _row(
    BuildContext context,
    double width, {
    required bool onSheet,
    required String? name,
  }) {
    final l = BoardL10n.of(context);
    final c = controller;
    final touch = BoardDensity.of(context).isTouch;
    final sheetButtons =
        (onSheet ? profileSheetExtra : 0.0) +
        (c.profile.id == BoardProfile.notebook ? profilePaperExtra : 0.0) +
        extraActionsWidth;
    final profileInBar =
        !compact &&
        width >=
            (touch ? profileInBarMinTouch : profileInBarMinMouse) +
                sheetButtons;
    final window = MediaQuery.sizeOf(context).width;
    final roomForAll =
        !compact || name == null || _titleFits(context, width, name);
    final redoInBar = !compact || (window >= redoInBarMin && roomForAll);
    final insertInBar = !compact || (window >= insertInBarMin && roomForAll);
    const gap = SizedBox(width: BoardSpace.s);
    final history = EditorBuilder(
      controller: c,
      flags: EditorChange.document | EditorChange.settings,
      builder: (context, c, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CommandButton(controller: c, id: 'edit.undo', round: true),
          if (redoInBar)
            CommandButton(controller: c, id: 'edit.redo', round: true),
        ],
      ),
    );
    final mine = EditorBuilder(
      controller: c,
      flags: EditorChange.textEdit | EditorChange.settings,
      builder: (context, c, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: _mine(
          context,
          c,
          l,
          touch: touch,
          onSheet: onSheet,
          roomy: profileInBar,
          insertInBar: insertInBar,
        ),
      ),
    );
    final menu = Builder(
      builder: (b) => ChromeButton(
        key: const ValueKey('topbar:menu'),
        tooltip: l.menuLabel,
        icon: LucideIcons.ellipsis,
        round: true,
        onPressed: () => showTopBarMenu(
          b,
          controller: c,
          compact: compact,
          touch: touch,
          profile: !profileInBar,
          redo: !redoInBar,
          onInsert: touch && !insertInBar ? onInsert : null,
          onToggleLibrary: onToggleLibrary,
          onToggleInspector: onToggleInspector,
          onPageSettings: onPageSettings,
          onAddPage: onAddPage,
          onPages: onPages,
        ),
      ),
    );
    final lead = leading;
    final heading = title;
    return FocusTraversalGroup(
      child: Row(
        children: [
          if (lead != null) ...[
            GlassPanel(
              radius: BoardRadii.capsule,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: BoardDensity.of(context).minTarget,
                  minHeight: BoardDensity.of(context).minTarget,
                ),
                child: Center(widthFactor: 1, heightFactor: 1, child: lead),
              ),
            ),
            gap,
          ],
          Expanded(
            child: heading == null
                ? const SizedBox.shrink()
                : LayoutBuilder(
                    builder: (context, box) =>
                        box.maxWidth < TitleCapsule.minWidth
                        ? const SizedBox.shrink()
                        : Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TitleCapsule(
                              compact: compact,
                              child: heading,
                            ),
                          ),
                  ),
          ),
          gap,
          if (profileInBar) ...[
            GlassPanel(
              radius: BoardRadii.capsule,
              padding: const EdgeInsets.all(BoardSpace.xs / 2),
              child: ProfileSwitch(controller: c),
            ),
            gap,
          ],
          if (!compact) ...[
            GlassCapsule(children: [history]),
            gap,
          ],
          GlassCapsule(
            children: [if (compact) history, ...actions, mine, menu],
          ),
        ],
      ),
    );
  }

  List<Widget> _mine(
    BuildContext context,
    EditorController c,
    BoardL10n l, {
    required bool touch,
    required bool onSheet,
    required bool roomy,
    required bool insertInBar,
  }) {
    final insert = insertInBar ? onInsert : null;
    final editing = touch && c.textEdit != null;
    return [
      if (editing)
        ChromeButton(
          key: const ValueKey('topbar:done'),
          tooltip: l.doneLabel,
          fitContent: true,
          round: true,
          foreground: BoardTheme.of(context).accent,
          onPressed: c.commitTextEdit,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
            child: Text(
              l.doneLabel,
              maxLines: 1,
              style: BoardType.of(
                context,
              ).headline.copyWith(color: BoardTheme.of(context).accent),
            ),
          ),
        ),
      if (touch && insert != null && !(compact && editing))
        Builder(
          builder: (b) => ChromeButton(
            key: const ValueKey('topbar:insert'),
            tooltip: l.insertLabel,
            icon: LucideIcons.plus,
            round: true,
            onPressed: () => insert(b),
          ),
        ),
      if (!compact && c.profile.id == BoardProfile.notebook)
        PaperBarButton(controller: c, labelled: roomy),
      if (!compact && onSheet)
        SheetBarButtons(onAddPage: onAddPage, onPages: onPages),
      if (!compact) ...[
        ChromeButton(
          key: const ValueKey('topbar:library'),
          tooltip: l.librariesToggle,
          icon: LucideIcons.panelLeft,
          round: true,
          isToggle: true,
          selected: libraryOpen,
          onPressed: onToggleLibrary,
        ),
        ChromeButton(
          key: const ValueKey('topbar:inspector'),
          tooltip: l.inspectorToggle,
          icon: LucideIcons.panelRight,
          round: true,
          isToggle: true,
          selected: inspectorOpen,
          onPressed: onToggleInspector,
        ),
      ],
    ];
  }
}

class TitleCapsule extends StatelessWidget {
  const TitleCapsule({super.key, required this.child, this.compact = false});

  static const double minWidth = 56;

  final Widget child;

  final bool compact;

  static TextStyle styleOf(BuildContext context, {required bool compact}) {
    final type = BoardType.of(context);
    return compact && type.isTouch
        ? type.subhead.copyWith(fontWeight: type.headline.fontWeight)
        : type.headline;
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return GlassPanel(
      radius: BoardRadii.capsule,
      child: SizedBox(
        height: BoardDensity.of(context).minTarget,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? BoardSpace.xs : BoardSpace.m,
          ),
          child: Center(
            widthFactor: 1,
            child: DefaultTextStyle.merge(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: styleOf(context, compact: compact).copyWith(color: t.text),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
