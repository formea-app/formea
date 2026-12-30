library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/widgets.dart';

import '../context/contextual_bar.dart';
import '../context/selection_style.dart';
import '../context/style_buttons.dart';
import '../dock/tool_dock.dart' show dockSlotWidth;
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/glass.dart';
import '../widgets/surfaces.dart';

class TextEditBar extends StatelessWidget {
  const TextEditBar({
    super.key,
    required this.controller,
    this.bottomInset = 0,
    this.trailing,
  });

  final EditorController controller;

  final double bottomInset;

  final Widget? trailing;

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: controller,
    flags:
        EditorChange.textEdit | EditorChange.selection | EditorChange.document,
    builder: (context, c, _) {
      if (c.textEdit == null) return const SizedBox.shrink();
      final l = BoardL10n.of(context);
      final target = BoardDensity.of(context).minTarget;
      final sticky = SelectionStyle.of(c).sticky;
      List<Widget> controls([double? slot]) => [
        if (sticky) FillButton(controller: c, slotWidth: slot),
        ...textStyleControls(c, l, underline: false, slot: slot),
      ];
      return Semantics(
        container: true,
        label: l.textStyleLabel,
        explicitChildNodes: true,
        child: Padding(
          key: const ValueKey('textbar'),
          padding: const EdgeInsets.all(
            BoardSpace.s,
          ).add(EdgeInsets.only(bottom: bottomInset)),
          child: Center(
            child: GlassPanel(
              radius: BoardRadii.capsule,
              padding: const EdgeInsets.all(BoardSpace.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: LayoutBuilder(
                      builder: (context, box) => SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: FocusTraversalGroup(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: controls(
                              dockSlotWidth(
                                box.maxWidth - fontSizeFieldWidth,
                                controls().length - 1,
                                target,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (trailing case final Widget button) ...[
                    const BarDivider(),
                    button,
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
