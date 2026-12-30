library;

import 'dart:math' as math;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../context/selection_style.dart';
import '../editor_builder.dart';
import '../inspector/inspector_parts.dart';
import '../inspector/style_tab.dart';
import '../inspector/text_tab.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/popover.dart';
import '../widgets/sheet.dart';
import 'chrome_scope.dart';

const List<String> moreSheetGroupIds = [
  'arrange.group',
  'arrange.ungroup',
  'arrange.lock',
];

const List<String> moreSheetOrderIds = [
  'arrange.bringToFront',
  'arrange.sendToBack',
];

const List<String> moreSheetAlignIds = [
  'arrange.alignLeft',
  'arrange.alignCenter',
  'arrange.alignRight',
  'arrange.alignTop',
  'arrange.alignMiddle',
  'arrange.alignBottom',
];

const List<String> moreSheetDistributeIds = [
  'arrange.distributeH',
  'arrange.distributeV',
];

const List<String> moreSheetStyleClipboardIds = [
  'format.copyStyle',
  'format.pasteStyle',
];

class MoreSheet extends StatelessWidget {
  const MoreSheet({
    super.key,
    required this.controller,
    this.onClose,
    this.edit = const [],
  });

  final EditorController controller;

  final VoidCallback? onClose;

  final List<String> edit;

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: controller,
    flags:
        EditorChange.selection | EditorChange.document | EditorChange.settings,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      final children = <Widget>[];
      if (c.selection.isNotEmpty) {
        if (c.movableSelection.isEmpty) {
          children.add(
            InspectorSection(
              title: l.groupingLabel,
              child: CommandWrap(controller: c, ids: const ['arrange.lock']),
            ),
          );
        } else {
          final style = SelectionStyle.of(c);
          final several = c.canRun('arrange.alignLeft');
          children.addAll([
            if (edit.isNotEmpty)
              InspectorSection(
                title: l.editSectionLabel,
                child: CommandWrap(controller: c, ids: edit, onRun: onClose),
              ),
            StyleTab(controller: c),
            if (style.text) TextTab(controller: c),
            InspectorSection(
              title: l.groupingLabel,
              child: CommandWrap(controller: c, ids: moreSheetGroupIds),
            ),
            InspectorSection(
              title: l.orderLabel,
              child: CommandWrap(controller: c, ids: moreSheetOrderIds),
            ),
            if (several) ...[
              InspectorSection(
                title: l.alignLabel,
                child: CommandWrap(controller: c, ids: moreSheetAlignIds),
              ),
              InspectorSection(
                title: l.distributeLabel,
                child: CommandWrap(controller: c, ids: moreSheetDistributeIds),
              ),
            ],
            InspectorSection(
              title: l.styleClipboardLabel,
              child: CommandWrap(
                controller: c,
                ids: moreSheetStyleClipboardIds,
              ),
            ),
          ]);
        }
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(title: l.formatTitle, onClose: onClose),
          Flexible(
            child: SingleChildScrollView(
              key: const ValueKey('more:scroll'),
              padding: const EdgeInsets.fromLTRB(
                BoardSpace.l,
                0,
                BoardSpace.l,
                BoardSpace.l,
              ),
              child: FocusTraversalGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

const double moreSheetWidth = 300;

Future<void> showMoreSheet(
  BuildContext context,
  EditorController controller, {
  required Rect anchor,
  List<String> edit = const [],
}) {
  final height = MediaQuery.sizeOf(context).height;
  return showAdaptiveSurface<void>(
    context: context,
    anchor: anchor,
    preferAbove: true,
    sheetSize: BoardSheetSize.detents,
    padding: EdgeInsets.zero,
    builder: (sheetContext, inSheet) {
      final content = MoreSheet(
        controller: controller,
        edit: edit,
        onClose: () => closeRouteOf(sheetContext),
      );
      if (inSheet) return content;
      return SizedBox(
        width: moreSheetWidth,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: math.min(560, height * 0.7)),
          child: content,
        ),
      );
    },
  );
}
