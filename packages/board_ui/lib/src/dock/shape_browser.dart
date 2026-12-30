library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/widgets.dart';

import '../l10n/generated/board_l10n.dart';
import '../library/shape_library_view.dart';
import '../notebook/notebook_surface.dart';
import '../widgets/popover.dart';
import '../widgets/sheet.dart';

Future<void> showShapeBrowser(
  BuildContext context,
  EditorController controller, {
  ValueChanged<ShapeDef>? onPicked,
}) => showNotebookSurface<void>(
  context: context,
  startFull: true,
  panelSize: const Size(440, 600),
  builder: (browserContext, inSheet) {
    final l = BoardL10n.of(browserContext);
    void close() => closeRouteOf(browserContext);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(title: l.allShapes, onClose: close),
        Expanded(
          child: ShapeLibraryView(
            controller: controller,
            expandAll: true,
            autofocusSearch: !inSheet,
            onUsed: close,
            onPicked: onPicked == null
                ? null
                : (def) {
                    close();
                    onPicked(def);
                  },
          ),
        ),
      ],
    );
  },
);
