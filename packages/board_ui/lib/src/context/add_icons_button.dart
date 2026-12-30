library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../library/library_panel.dart';
import '../widgets/buttons.dart';
import '../widgets/surfaces.dart';

String? missingLibraryOf(EditorController c) {
  for (final id in c.selection.ids) {
    final n = c.document.node(id);
    if (n is! ShapeNode || c.shapes.has(n.shape)) continue;
    final standIn = c.shapes.resolve(n.shape);
    if (standIn.id == n.shape) return standIn.library;
  }
  return null;
}

class AddIconsButton extends StatefulWidget {
  const AddIconsButton({
    super.key,
    required this.controller,
    this.compact = false,
  });

  final EditorController controller;

  final bool compact;

  @override
  State<AddIconsButton> createState() => _AddIconsButtonState();
}

class _AddIconsButtonState extends State<AddIconsButton> {
  String? _library;
  Future<String?>? _name;
  void Function()? _unlisten;

  @override
  void initState() {
    super.initState();
    final shapes = widget.controller.shapes;
    if (shapes is MapShapeRegistry) {
      _unlisten = shapes.changed.listen((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _unlisten?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final missing = LibraryManagerScope.missingOf(context);
    final library = missing == null
        ? null
        : missingLibraryOf(widget.controller);
    if (missing == null || library == null) return const SizedBox.shrink();
    if (library != _library) {
      _library = library;
      _name = missing.nameOf(library);
    }
    return FutureBuilder(
      future: _name,
      builder: (context, snap) {
        final name = snap.data;
        if (name == null) return const SizedBox.shrink();
        final sentence = BoardL10n.of(context).addIconsOf(name);
        void add() => missing.add(context, library);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: sentence,
              button: true,
              onTap: add,
              excludeSemantics: true,
              child: BoardButton(
                key: const ValueKey('bar:addIcons'),
                label: widget.compact ? name : sentence,
                icon: widget.compact ? LucideIcons.plus : null,
                locked: missing.locked,
                style: BoardButtonStyle.plain,
                size: BoardButtonSize.small,
                onPressed: add,
              ),
            ),
            const BarDivider(),
          ],
        );
      },
    );
  }
}
