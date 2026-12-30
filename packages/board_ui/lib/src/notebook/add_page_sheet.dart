library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../commands/page_file_commands.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/popover.dart';
import '../widgets/sheet.dart';
import 'notebook_pickers.dart';
import 'notebook_surface.dart';
import 'notebook_tiles.dart';

enum AddPageMode { add, changePaper }

const Size addPagePanelSize = Size(400, 580);

Future<void> showAddPageSheet(
  BuildContext context,
  EditorController controller, {
  AddPageMode mode = AddPageMode.add,
  Rect? anchor,
}) => showNotebookSurface<void>(
  context: context,
  anchor: anchor,
  startFull: mode == AddPageMode.add,
  panelSize: addPagePanelSize,
  builder: (c, _) => AddPageSheet(
    controller: controller,
    mode: mode,
    onDone: () => closeRouteOf(c),
  ),
);

class AddPageSheet extends StatefulWidget {
  const AddPageSheet({
    super.key,
    required this.controller,
    this.mode = AddPageMode.add,
    this.onDone,
  });

  final EditorController controller;

  final AddPageMode mode;

  final VoidCallback? onDone;

  @override
  State<AddPageSheet> createState() => _AddPageSheetState();
}

class _AddPageSheetState extends State<AddPageSheet> {
  ColorValue? _color;

  bool get _change => widget.mode == AddPageMode.changePaper;

  PageNode? _page(EditorController c) => switch (c.document.node(c.pageId)) {
    final PageNode p => p,
    _ => null,
  };

  Vec2 _size(EditorController c) {
    final own = _page(c)?.paperSize;
    if (own != null) return own;
    final d = c.profile.pageDefaults;
    final w = d[K.paperW], h = d[K.paperH];
    return w is num && h is num && w > 0 && h > 0
        ? Vec2(w.toDouble(), h.toDouble())
        : PaperSize.a4.size();
  }

  void _pick(EditorController c, String id, ColorValue color) {
    final size = _size(c);
    final props = <String, Object?>{
      K.paperW: size.x,
      K.paperH: size.y,
      K.paper: id == PaperTemplates.blank ? null : id,
      K.bg: color.toHex(),
      K.paperAsset: null,
      K.paperAssetPage: null,
    };
    final command = _change ? 'page.setPaper' : 'page.add';
    if (c.canRun(command)) c.run(command, props);
    widget.onDone?.call();
  }

  void _likeThisPage(EditorController c) {
    if (c.canRun('page.add')) c.run('page.add');
    widget.onDone?.call();
  }

  void _fromFile(EditorController c, String command) {
    widget.onDone?.call();
    if (c.canRun(command)) c.run(command);
  }

  void _recolour(EditorController c, ColorValue color) {
    setState(() => _color = color);
    if (_change && c.canRun('page.setPaper')) {
      c.run('page.setPaper', {K.bg: color.toHex()});
    }
  }

  Widget _firstRow(
    BoardL10n l,
    EditorController c,
    PageNode? page,
    Vec2 size,
    ColorValue own,
    NotebookTileGridDelegate delegate,
  ) {
    final tiles = <Widget>[
      NotebookTile(
        key: const ValueKey('addPage:like'),
        label: l.notebookLikeThisPage,
        onTap: () => _likeThisPage(c),
        preview: PaperPreview(
          template: page?.paper,
          paperWidth: size.x,
          paperHeight: size.y,
          color: own,
        ),
      ),
      for (final (id, label, icon) in [
        (addPdfPagesCommand, l.addPageFromPdf, LucideIcons.fileText),
        (addPicturePagesCommand, l.addPageFromPhotos, LucideIcons.image),
      ])
        if (c.canRun(id))
          NotebookTile(
            key: ValueKey('addPage:$id'),
            label: label,
            onTap: () => _fromFile(c, id),
            preview: _FilePaper(size: size, icon: icon),
          ),
    ];
    return notebookGrid(
      delegate: delegate,
      count: tiles.length,
      builder: (context, i) => tiles[i],
    );
  }

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: widget.controller,
    flags: EditorChange.page | EditorChange.document,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      final page = _page(c);
      final size = _size(c);
      final own = page?.background ?? PaperColors.white.color;
      final color = _color ?? own;
      final current = page?.paper ?? PaperTemplates.blank;
      final delegate = NotebookTileGridDelegate(
        previewRatio: sheetPreviewRatio(size.x, size.y),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: CommandUi.label(l, _change ? 'page.setPaper' : 'page.add'),
            onClose: _change ? null : widget.onDone,
            trailing: _change && widget.onDone != null
                ? BoardButton(
                    key: const ValueKey('addPage:done'),
                    label: l.doneLabel,
                    style: BoardButtonStyle.plain,
                    size: BoardButtonSize.medium,
                    onPressed: widget.onDone,
                  )
                : null,
          ),
          Expanded(
            child: CustomScrollView(
              key: const ValueKey('addPage:scroll'),
              slivers: [
                if (!_change) _firstRow(l, c, page, size, own, delegate),
                notebookHeading(l.notebookPaperColorLabel),
                notebookBox(
                  NotebookSwatchRow(
                    keyPrefix: 'addPage:color',
                    swatches: paperSwatches(l),
                    selected: color,
                    onChanged: (v) => _recolour(c, v),
                  ),
                ),
                ...paperTemplateSlivers(
                  l: l,
                  width: size.x,
                  height: size.y,
                  color: color,
                  selected: _change ? current : null,
                  onPick: (id) => _pick(c, id, color),
                  keyPrefix: 'addPage:paper',
                ),
                const SliverToBoxAdapter(child: SizedBox(height: BoardSpace.l)),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _FilePaper extends StatelessWidget {
  const _FilePaper({required this.size, required this.icon});

  final Vec2 size;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      PaperPreview(
        paperWidth: size.x,
        paperHeight: size.y,
        color: PaperColors.white.color,
      ),
      Icon(icon, size: 26, color: BoardTheme.light.textMuted),
    ],
  );
}
