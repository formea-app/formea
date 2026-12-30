library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../commands/command_button.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/controls.dart';
import '../widgets/grouped_list.dart';

class InspectorCard extends StatelessWidget {
  const InspectorCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(BoardSpace.m),
  });

  final Widget child;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return DecoratedBox(
      decoration: BoardShape.decoration(
        radius: BoardRadii.of(context).card,
        color: RaisedSurface.isAbove(context)
            ? Color.alphaBlend(t.fill, t.raised)
            : t.chrome,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class InspectorSection extends StatelessWidget {
  const InspectorSection({super.key, required this.title, required this.child});

  final String title;

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      InspectorHeader(title),
      InspectorCard(child: child),
    ],
  );
}

class InspectorHeader extends StatelessWidget {
  const InspectorHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      BoardSpace.m,
      BoardSpace.l,
      BoardSpace.m,
      BoardSpace.xs + 2,
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: BoardType.of(
        context,
      ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
    ),
  );
}

class InspectorRows extends StatelessWidget {
  const InspectorRows({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: BoardSpace.l),
      child: InspectorCard(
        padding: const EdgeInsetsDirectional.only(start: BoardSpace.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Container(
                  height: BoardShape.hairline(context),
                  color: t.border,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class InspectorSwitch extends StatelessWidget {
  const InspectorSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;

  final bool? value;

  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return MergeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: value == null ? null : () => onChanged(!value!),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: BoardDensity.of(context).minTarget,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: BoardSpace.s),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: BoardType.of(context).body.copyWith(color: t.text),
                  ),
                ),
                const SizedBox(width: BoardSpace.s),
                BoardSwitch(value: value ?? false, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CommandWrap extends StatelessWidget {
  const CommandWrap({
    super.key,
    required this.controller,
    required this.ids,
    this.onRun,
  });

  final EditorController controller;

  final List<String> ids;

  final VoidCallback? onRun;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: BoardSpace.xs,
    runSpacing: BoardSpace.xs,
    children: [
      for (final id in ids)
        CommandButton(controller: controller, id: id, onRun: onRun),
    ],
  );
}

class FieldPair extends StatelessWidget {
  const FieldPair({super.key, required this.first, required this.second});

  final Widget first;

  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: first),
      const SizedBox(width: BoardSpace.s),
      Expanded(child: second),
    ],
  );
}
