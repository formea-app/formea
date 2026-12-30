library;

import 'dart:async';

import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';

import '../l10n/generated/app_l10n.dart';
import '../shell/dialogs.dart' show showRenameDialog;
import 'my_shapes_store.dart';

Future<void> showMyShapesSheet(
  BuildContext context,
  MyShapesStore store, {
  required StyleTheme style,
}) => showBoardSheet<void>(
  context: context,
  size: BoardSheetSize.detents,
  builder: (_) => MyShapesSheet(store: store, style: style),
);

class MyShapesSheet extends StatefulWidget {
  const MyShapesSheet({super.key, required this.store, required this.style});

  final MyShapesStore store;

  final StyleTheme style;

  @override
  State<MyShapesSheet> createState() => _MyShapesSheetState();
}

class _MyShapesSheetState extends State<MyShapesSheet> {
  bool _failed = false;

  Future<void> _rename(MyShape shape) async {
    final name = await showRenameDialog(context, shape.name);
    if (name == null || name.trim().isEmpty || name.trim() == shape.name) {
      return;
    }
    final ok = await widget.store.rename(shape.id, name);
    if (mounted) setState(() => _failed = !ok);
  }

  Future<void> _remove(MyShape shape) async {
    final l = AppL10n.of(context);
    final yes = await showBoardConfirm(
      context: context,
      title: l.myShapesRemoveTitle(shape.name),
      message: l.myShapesRemoveBody,
      confirmLabel: l.myShapesRemove,
      destructive: true,
    );
    if (!yes) return;
    final ok = await widget.store.remove(shape.id);
    if (mounted) setState(() => _failed = !ok);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.myShapesTitle,
          onClose: () => closeRouteOf(context),
        ),
        if (_failed)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BoardSpace.l,
              vertical: BoardSpace.xs,
            ),
            child: Text(
              l.shapeUploadFailed,
              style: type.callout.copyWith(color: t.danger),
            ),
          ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.store,
            builder: (context, _) {
              final shapes = widget.store.shapes;
              if (shapes.isEmpty) {
                return Center(
                  child: Text(
                    l.myShapesNone,
                    key: const ValueKey('myShapes:none'),
                    style: type.callout.copyWith(color: t.textMuted),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  BoardSpace.l,
                  BoardSpace.xs,
                  BoardSpace.l,
                  BoardSpace.l,
                ),
                itemCount: shapes.length,
                itemBuilder: (context, i) => _ShapeRow(
                  key: ValueKey('myShapes:row:${shapes[i].id}'),
                  shape: shapes[i],
                  style: widget.style,
                  onRename: () => unawaited(_rename(shapes[i])),
                  onRemove: () => unawaited(_remove(shapes[i])),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ShapeRow extends StatelessWidget {
  const _ShapeRow({
    super.key,
    required this.shape,
    required this.style,
    required this.onRename,
    required this.onRemove,
  });

  final MyShape shape;
  final StyleTheme style;
  final VoidCallback onRename;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BoardSpace.xs),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(BoardRadii.of(context).field),
              border: Border.all(color: t.border),
            ),
            child: ShapeThumbnail(def: shape.def, style: style, side: 36),
          ),
          const SizedBox(width: BoardSpace.m),
          Expanded(
            child: Text(
              shape.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: type.body.copyWith(color: t.text),
            ),
          ),
          const SizedBox(width: BoardSpace.s),
          BoardButton(
            key: ValueKey('myShapes:rename:${shape.id}'),
            label: l.myShapesRename,
            style: BoardButtonStyle.tinted,
            size: BoardButtonSize.small,
            onPressed: onRename,
          ),
          const SizedBox(width: BoardSpace.xs),
          BoardButton(
            key: ValueKey('myShapes:remove:${shape.id}'),
            label: l.myShapesRemove,
            style: BoardButtonStyle.tinted,
            size: BoardButtonSize.small,
            destructive: true,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
