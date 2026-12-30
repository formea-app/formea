library;

import 'package:board_ui/src/menu/menu_pages.dart';
import 'package:board_ui/src/menu/menu_parts.dart';
import 'package:board_ui/src/menu/menu_row.dart';
import 'package:board_ui/src/theme/board_theme.dart';
import 'package:board_ui/src/widgets/board_search_field.dart';
import 'package:board_ui/src/widgets/buttons.dart';
import 'package:board_ui/src/widgets/capsule.dart';
import 'package:board_ui/src/widgets/chrome_button.dart';
import 'package:board_ui/src/widgets/controls.dart';
import 'package:board_ui/src/widgets/glass.dart';
import 'package:board_ui/src/widgets/grouped_list.dart';
import 'package:board_ui/src/widgets/notice.dart';
import 'package:board_ui/src/widgets/screen_scaffold.dart';
import 'package:board_ui/src/widgets/segmented.dart';
import 'package:board_ui/src/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'catalog_text.dart';

export 'catalog_text.dart';

class DesignCatalog extends StatefulWidget {
  const DesignCatalog({super.key, required this.text, this.wide = false});

  final CatalogText text;

  final bool wide;

  @override
  State<DesignCatalog> createState() => _DesignCatalogState();
}

class _DesignCatalogState extends State<DesignCatalog> {
  late final TextEditingController _typed = TextEditingController(
    text: widget.text.typedName,
  );
  late final TextEditingController _search = TextEditingController(
    text: widget.text.typedSearch,
  );
  int _tool = 0;
  int _profile = 1;
  final Set<int> _subjects = {1};
  bool _snap = true;
  double _slider = 0.4;

  @override
  void dispose() {
    _typed.dispose();
    _search.dispose();
    super.dispose();
  }

  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: BoardSpace.l),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: BoardSpace.s,
      children: [GroupedHeader(title), ...children],
    ),
  );

  List<Widget> _sections(BuildContext context) {
    final s = widget.text;
    final t = BoardTheme.of(context);
    final names = s.sections;
    return [
      _section(names[0], [
        BoardButton(
          label: s.create,
          icon: LucideIcons.plus,
          expand: true,
          onPressed: () {},
        ),
        Wrap(
          spacing: BoardSpace.s,
          runSpacing: BoardSpace.s,
          children: [
            BoardButton(
              label: s.share,
              style: BoardButtonStyle.tinted,
              size: BoardButtonSize.medium,
              icon: LucideIcons.share,
              onPressed: () {},
            ),
            BoardButton(
              label: s.duplicate,
              style: BoardButtonStyle.gray,
              size: BoardButtonSize.medium,
              onPressed: () {},
            ),
            BoardButton(
              label: s.more,
              style: BoardButtonStyle.plain,
              size: BoardButtonSize.medium,
              onPressed: () {},
            ),
            BoardButton(
              label: s.delete,
              size: BoardButtonSize.medium,
              destructive: true,
              onPressed: () {},
            ),
            BoardButton(
              label: s.delete,
              style: BoardButtonStyle.tinted,
              size: BoardButtonSize.small,
              destructive: true,
              onPressed: () {},
            ),
            BoardButton(
              label: s.create,
              size: BoardButtonSize.small,
              busy: true,
              onPressed: () {},
            ),
            BoardButton(
              label: s.share,
              size: BoardButtonSize.small,
              style: BoardButtonStyle.gray,
              onPressed: null,
            ),
          ],
        ),
      ]),
      _section(names[1], [
        Wrap(
          spacing: BoardSpace.s,
          runSpacing: BoardSpace.s,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChromeButton(
              tooltip: s.create,
              icon: LucideIcons.plus,
              onPressed: () {},
            ),
            ChromeButton(
              tooltip: s.tools[0],
              icon: LucideIcons.pen,
              selected: true,
              onPressed: () {},
            ),
            ChromeButton(tooltip: s.undo, icon: LucideIcons.undo2),
            GlassIconButton(
              icon: LucideIcons.chevronLeft,
              tooltip: s.more,
              onPressed: () {},
            ),
            GlassCapsule(
              children: [
                ChromeButton(
                  tooltip: s.undo,
                  icon: LucideIcons.undo2,
                  onPressed: () {},
                ),
                ChromeButton(
                  tooltip: s.undo,
                  icon: LucideIcons.redo2,
                  onPressed: () {},
                ),
                ChromeButton(
                  tooltip: s.more,
                  icon: LucideIcons.ellipsis,
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ]),
      _section(names[2], [
        BoardTextField(label: s.name, placeholder: s.untitled),
        BoardTextField(controller: _typed),
        const BoardSearchField(),
        BoardSearchField(controller: _search, showCancel: true),
      ]),
      _section(names[3], [
        BoardSegmented<int>(
          segments: [
            for (var i = 0; i < s.tools.length; i++) Segment(i, s.tools[i]),
          ],
          selected: _tool,
          onChanged: (v) => setState(() => _tool = v),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: BoardSegmented<int>(
            compact: true,
            segments: [
              for (var i = 0; i < s.profiles.length; i++)
                Segment(i, s.profiles[i]),
            ],
            selected: _profile,
            onChanged: (v) => setState(() => _profile = v),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: BoardSegmented<int>(
            compact: true,
            segments: [
              Segment(0, s.tools[0], icon: LucideIcons.pen),
              Segment(1, s.tools[1], icon: LucideIcons.highlighter),
              Segment(2, s.tools[2], icon: LucideIcons.eraser),
            ],
            selected: _tool,
            onChanged: (v) => setState(() => _tool = v),
          ),
        ),
      ]),
      _section(names[4], [
        Wrap(
          spacing: BoardSpace.s,
          runSpacing: BoardSpace.s,
          children: [
            for (var i = 0; i < s.subjects.length; i++)
              FilterCapsule(
                label: s.subjects[i],
                selected: _subjects.contains(i),
                color: i == 3 ? const Color(0xFFAF52DE) : null,
                onPressed: () => setState(() {
                  if (!_subjects.remove(i)) _subjects.add(i);
                }),
              ),
          ],
        ),
      ]),
      _section(names[5], [
        GroupedSection(
          children: [
            GroupedRow(
              title: s.snap,
              icon: LucideIcons.grid3x3,
              iconColor: const Color(0xFF34C759),
              trailing: BoardSwitch(
                value: _snap,
                onChanged: (v) => setState(() => _snap = v),
              ),
            ),
            GroupedRow(
              title: s.lined,
              icon: LucideIcons.ruler,
              iconColor: const Color(0xFFFF9500),
              trailing: const BoardSwitch(value: false, onChanged: null),
            ),
          ],
        ),
        BoardSlider(
          value: _slider,
          onChanged: (v) => setState(() => _slider = v),
        ),
      ]),
      _section(names[6], [
        GroupedSection(
          header: s.paper,
          footer: s.footer,
          children: [
            GroupedRow(
              title: s.paperStyle,
              icon: LucideIcons.fileText,
              iconColor: const Color(0xFF007AFF),
              value: s.lined,
              chevron: true,
              onTap: () {},
            ),
            GroupedRow(
              title: s.pageSize,
              icon: LucideIcons.ruler,
              iconColor: const Color(0xFF5856D6),
              value: 'A4',
              chevron: true,
              onTap: () {},
            ),
            GroupedRow(
              title: s.deleteNotebook,
              destructive: true,
              onTap: () {},
            ),
          ],
        ),
      ]),
      _section(names[7], [
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(width: 260, child: CatalogMenu(text: s)),
        ),
      ]),
      _section(names[8], [
        Align(
          alignment: Alignment.centerLeft,
          child: BoardNotice(
            message: s.pageDeleted,
            icon: LucideIcons.trash2,
            actionLabel: s.undo,
            onAction: () {},
          ),
        ),
      ]),
      _section(names[9], [
        SizedBox(
          height: 96,
          child: Stack(
            children: [
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final c in const [
                      Color(0xFFFF9500),
                      Color(0xFF34C759),
                      Color(0xFF007AFF),
                      Color(0xFFAF52DE),
                    ])
                      Expanded(child: ColoredBox(color: c)),
                  ],
                ),
              ),
              Center(
                child: GlassPanel(
                  blur: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: BoardSpace.l,
                    vertical: BoardSpace.s,
                  ),
                  child: Text(
                    s.sections[9],
                    style: BoardType.of(
                      context,
                    ).headline.copyWith(color: t.text),
                  ),
                ),
              ),
            ],
          ),
        ),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.text;
    final sections = _sections(context);
    final margin = BoardMetrics.screenMargin(MediaQuery.sizeOf(context).width);
    final Widget body;
    if (widget.wide) {
      const columns = [
        [0, 1, 2],
        [3, 4, 5, 8, 9],
        [6, 7],
      ];
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: BoardSpace.xl,
        children: [
          for (final col in columns)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final i in col) sections[i]],
              ),
            ),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: sections,
      );
    }
    return BoardRootScreen(
      title: s.title,
      actions: [
        ChromeButton(
          tooltip: s.create,
          icon: LucideIcons.plus,
          onPressed: () {},
        ),
        ChromeButton(
          tooltip: s.more,
          icon: LucideIcons.ellipsis,
          onPressed: () {},
        ),
      ],
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          sliver: SliverToBoxAdapter(child: body),
        ),
      ],
    );
  }
}

class CatalogMenu extends StatelessWidget {
  const CatalogMenu({super.key, required this.text, this.onTap});

  final CatalogText text;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final m = text.menu;
    final keys = !BoardType.of(context).isTouch;
    final tap = onTap ?? () {};
    Widget rows(List<Widget?> list) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: menuRowsWithSeparators(list),
    );
    return BoardMenuPanel(
      child: BoardMenuPages(
        builder: (pageContext) => rows([
          MenuRow(
            label: m[0],
            icon: LucideIcons.scissors,
            shortcut: keys ? '⌘X' : null,
            onTap: tap,
          ),
          MenuRow(
            label: m[1],
            icon: LucideIcons.copy,
            shortcut: keys ? '⌘C' : null,
            onTap: tap,
          ),
          MenuRow(label: m[2], icon: LucideIcons.clipboard, onTap: null),
          MenuRow(label: m[3], icon: LucideIcons.copy, onTap: tap),
          null,
          MenuRow(
            key: const ValueKey('catalog:arrange'),
            label: m[4],
            icon: LucideIcons.bringToFront,
            trailing: const MenuChevron(),
            onTap: () => BoardMenuPages.of(pageContext).open(
              m[4],
              (_) => rows([
                for (final a in text.arrange)
                  MenuRow(label: a, icon: LucideIcons.layers, onTap: tap),
              ]),
            ),
          ),
          MenuRow(label: m[5], checked: true, onTap: tap),
          null,
          MenuRow(
            key: const ValueKey('catalog:delete'),
            label: m[6],
            icon: LucideIcons.trash2,
            danger: true,
            onTap: tap,
          ),
        ]),
      ),
    );
  }
}
