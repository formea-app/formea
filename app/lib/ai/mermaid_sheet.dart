library;

import 'dart:async';

import 'package:board_ai/board_ai.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';

Future<MermaidDiagram?> showMermaidSheet(
  BuildContext context, {
  String initialText = '',
}) => showBoardSheet<MermaidDiagram>(
  context: context,
  size: BoardSheetSize.content,
  builder: (_) => MermaidSheet(initialText: initialText),
);

String? describeMermaidError(AppL10n l, MermaidError e) => switch (e.problem) {
  MermaidProblem.empty => null,
  MermaidProblem.tooLong => l.mermaidTooLong(maxMermaidChars),
  MermaidProblem.unsupportedKind => l.mermaidUnsupportedKind(e.detail),
  MermaidProblem.noHeader => l.mermaidNoHeader,
  MermaidProblem.syntax => l.mermaidSyntax(e.line, e.detail),
  MermaidProblem.unsupported => l.mermaidUnsupported(e.line),
  MermaidProblem.groupLink => l.mermaidGroupLink(e.line, e.detail),
  MermaidProblem.unclosed => l.mermaidUnclosed(e.line, e.detail),
  MermaidProblem.tooManyNodes || MermaidProblem.tooManyEdges =>
    l.mermaidTooMany(AiDiagram.maxNodes, AiDiagram.maxEdges),
  MermaidProblem.noNodes => l.mermaidNoNodes,
};

class _NotDrawn extends StatelessWidget {
  const _NotDrawn(this.lines);

  final List<MermaidLine> lines;

  static const int _most = 40;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final style = BoardType.of(context).caption.copyWith(color: t.textMuted);
    return Column(
      key: const ValueKey('mermaid:notDrawn'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.mermaidNotDrawn(lines.length),
          style: style.copyWith(color: t.text),
        ),
        for (final line in lines.take(_most))
          Text(l.mermaidNotDrawnLine(line.line, line.text), style: style),
        if (lines.length > _most)
          Text(l.mermaidNotDrawnMore(lines.length - _most), style: style),
      ],
    );
  }
}

class MermaidSheet extends StatefulWidget {
  const MermaidSheet({super.key, this.initialText = ''});

  final String initialText;

  @override
  State<MermaidSheet> createState() => _MermaidSheetState();
}

class _MermaidSheetState extends State<MermaidSheet> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialText,
  );
  MermaidDiagram? _diagram;
  MermaidError? _error;

  @override
  void initState() {
    super.initState();
    _read();
    _text.addListener(() => setState(_read));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _read() {
    try {
      _diagram = readMermaid(_text.text);
      _error = null;
    } on MermaidError catch (e) {
      _diagram = null;
      _error = e;
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (!mounted || text == null || text.trim().isEmpty) return;
    _text.text = text.length > maxMermaidChars
        ? text.substring(0, maxMermaidChars)
        : text;
  }

  void _insert() {
    final diagram = _diagram;
    if (diagram == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(diagram);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final diagram = _diagram;
    final error = _error;
    final problem = error == null ? null : describeMermaidError(l, error);
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.l,
        BoardSpace.xs,
        BoardSpace.l,
        BoardSpace.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardTextField(
            key: const ValueKey('mermaid:text'),
            controller: _text,
            label: l.mermaidFieldLabel,
            placeholder: l.mermaidFieldHint,
            autofocus: true,
            maxLines: 9,
            minLines: 5,
            keyboardType: TextInputType.multiline,
            inputFormatters: [
              LengthLimitingTextInputFormatter(maxMermaidChars),
            ],
          ),
          const SizedBox(height: BoardSpace.s),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BoardButton(
              key: const ValueKey('mermaid:paste'),
              label: l.mermaidPaste,
              icon: LucideIcons.clipboardPaste,
              style: BoardButtonStyle.tinted,
              size: BoardButtonSize.small,
              onPressed: () => unawaited(_paste()),
            ),
          ),
          if (diagram != null) ...[
            const SizedBox(height: BoardSpace.m),
            Text(
              l.mermaidReady(
                l.mermaidElements(diagram.elements),
                l.mermaidLinks(diagram.links),
              ),
              key: const ValueKey('mermaid:ready'),
              style: type.callout.copyWith(color: t.text),
            ),
            if (diagram.notDrawn.isNotEmpty) ...[
              const SizedBox(height: BoardSpace.s),
              _NotDrawn(diagram.notDrawn),
            ],
          ],
          if (problem != null) ...[
            const SizedBox(height: BoardSpace.m),
            Text(
              problem,
              key: const ValueKey('mermaid:problem'),
              style: type.callout.copyWith(color: t.danger),
            ),
          ],
          const SizedBox(height: BoardSpace.m),
          Text(l.mermaidNote, style: type.caption.copyWith(color: t.textFaint)),
        ],
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: l.mermaidTitle,
            onClose: () => closeRouteOf(context),
          ),
          Flexible(child: SingleChildScrollView(child: body)),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.l,
              0,
              BoardSpace.l,
              BoardSpace.m,
            ),
            child: BoardButton(
              key: const ValueKey('mermaid:insert'),
              label: l.mermaidInsert,
              icon: LucideIcons.workflow,
              expand: true,
              onPressed: diagram == null ? null : _insert,
            ),
          ),
        ],
      ),
    );
  }
}
