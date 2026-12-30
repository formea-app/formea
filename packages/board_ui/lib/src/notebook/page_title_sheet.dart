library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../commands/command_ui.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/popover.dart';
import '../widgets/sheet.dart';
import '../widgets/text_field.dart';
import 'page_menu.dart' show goToPage;

Future<void> showPageTitleSheet(
  BuildContext context,
  EditorController controller,
  NodeId id,
) async {
  final page = controller.document.node(id);
  if (page is! PageNode) return;
  final title = await showBoardSheet<String>(
    context: context,
    size: BoardSheetSize.content,
    builder: (_) => _PageTitleSheet(current: page.title ?? ''),
  );
  if (title == null) return;
  goToPage(controller, id);
  if (controller.pageId == id && controller.canRun('page.setTitle')) {
    controller.run('page.setTitle', title);
  }
}

class _PageTitleSheet extends StatefulWidget {
  const _PageTitleSheet({required this.current});

  final String current;

  @override
  State<_PageTitleSheet> createState() => _PageTitleSheetState();
}

class _PageTitleSheetState extends State<_PageTitleSheet> {
  late final TextEditingController _field =
      TextEditingController(text: widget.current)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.current.length,
        );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: CommandUi.label(l, 'page.setTitle'),
          onClose: () => closeRouteOf(context),
          trailing: BoardButton(
            key: const ValueKey('pageTitle:done'),
            label: l.doneLabel,
            style: BoardButtonStyle.plain,
            size: BoardButtonSize.medium,
            onPressed: () => Navigator.of(context).pop(_field.text),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BoardSpace.l,
            BoardSpace.xs,
            BoardSpace.l,
            BoardSpace.l,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BoardTextField(
                key: const ValueKey('pageTitle:field'),
                controller: _field,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (v) => Navigator.of(context).pop(v),
              ),
              const SizedBox(height: BoardSpace.s),
              Text(
                l.notebookPageTitleHint,
                style: BoardType.of(
                  context,
                ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
