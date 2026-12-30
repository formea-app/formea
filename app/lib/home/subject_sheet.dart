library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart' show CoverDesigns;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_l10n.dart';
import '../storage/library_store.dart';
import 'subject_cells.dart';
import 'subject_style.dart';

final class SubjectDraft {
  const SubjectDraft({
    required this.name,
    required this.color,
    required this.icon,
  });

  final String name;

  final ColorValue color;

  final String icon;
}

Future<SubjectDraft?> showSubjectSheet(
  BuildContext context, {
  LibrarySubject? editing,
  ColorValue? color,
  bool focusName = false,
}) {
  final initial = SubjectDraft(
    name: editing?.name ?? '',
    color: editing?.color ?? color ?? CoverDesigns.palette.first,
    icon: editing?.icon ?? SubjectIcons.book,
  );
  return showBoardSheet<SubjectDraft>(
    context: context,
    size: BoardSheetSize.content,
    builder: (c) => SubjectSheet(
      initial: initial,
      editing: editing != null,
      focusName: focusName,
    ),
  );
}

Future<bool> confirmDeleteSubject(BuildContext context, String name) {
  final l = AppL10n.of(context);
  return showBoardConfirm(
    context: context,
    title: l.subjectDeleteTitle(name),
    message: l.subjectDeleteBody,
    confirmLabel: l.subjectDeleteAction,
    destructive: true,
  );
}

class SubjectSheet extends StatefulWidget {
  const SubjectSheet({
    super.key,
    required this.initial,
    this.editing = false,
    this.focusName = false,
  });

  final SubjectDraft initial;

  final bool editing;

  final bool focusName;

  @override
  State<SubjectSheet> createState() => _SubjectSheetState();
}

class _SubjectSheetState extends State<SubjectSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.initial.name)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.initial.name.length,
        );
  late ColorValue _color = widget.initial.color;
  late String _icon = SubjectIcons.resolve(widget.initial.icon);

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready => _name.text.trim().isNotEmpty;

  void _confirm() {
    if (!_ready) return;
    Navigator.of(
      context,
    ).pop(SubjectDraft(name: _name.text.trim(), color: _color, icon: _icon));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final target = BoardDensity.of(context).minTarget;
    final radius = BoardRadii.of(context).card;
    Widget group(Widget child) => DecoratedBox(
      decoration: BoardShape.decoration(radius: radius, color: t.fill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BoardSpace.s,
          vertical: BoardSpace.xs,
        ),
        child: child,
      ),
    );
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.l,
        BoardSpace.xs,
        BoardSpace.l,
        BoardSpace.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SubjectBadge(icon: _icon, color: _color, size: 64),
          ),
          const SizedBox(height: BoardSpace.l),
          BoardTextField(
            key: const ValueKey('subject:name'),
            controller: _name,
            placeholder: l.subjectNameHint,
            autofocus: widget.focusName,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _confirm(),
          ),
          GroupedHeader(l.subjectColorLabel),
          group(
            LayoutBuilder(
              builder: (context, box) {
                const colours = CoverDesigns.palette;
                final perRow = box.maxWidth / colours.length >= target
                    ? colours.length
                    : (colours.length / 2).ceil();
                return SubjectCells(
                  perRow: perRow,
                  height: math.max(target, 40),
                  children: [
                    for (final c in colours)
                      SubjectColourCell(
                        color: c,
                        selected: c == _color,
                        label: BoardL10n.of(context).colorLabel(c.toHex()),
                        onTap: () => setState(() => _color = c),
                      ),
                  ],
                );
              },
            ),
          ),
          GroupedHeader(l.subjectIconLabel),
          group(
            SubjectCells(
              perRow: 6,
              height: math.max(target, 40),
              children: [
                for (final id in SubjectIcons.all)
                  SubjectIconCell(
                    icon: id,
                    color: _color,
                    selected: id == _icon,
                    label: subjectIconName(l, id),
                    onTap: () => setState(() => _icon = id),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: widget.editing ? l.subjectEditTitle : l.subjectNewTitle,
          onClose: () => closeRouteOf(context),
          trailing: BoardButton(
            key: const ValueKey('subject:confirm'),
            label: widget.editing ? l.subjectSave : l.subjectCreate,
            style: BoardButtonStyle.plain,
            size: BoardButtonSize.medium,
            onPressed: _ready ? _confirm : null,
          ),
        ),
        Flexible(child: SingleChildScrollView(child: body)),
      ],
    );
  }
}
