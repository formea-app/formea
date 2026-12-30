library;

import 'dart:async';

import 'package:board_core/board_core.dart' show ShapeDef;
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart' show assetIdOf;
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../shell/notices.dart' show describeAiProblem;
import '../shell/shell_controller.dart' show AiRequest;
import 'ai_actions_left.dart';
import 'ai_client.dart';
import 'ai_shape.dart';

Future<AiShapeOutcome?> showAiShapeSheet(
  BuildContext context,
  AiRequest request, {
  required StyleTheme style,
  required bool canInsert,
}) => showBoardSheet<AiShapeOutcome>(
  context: context,
  size: BoardSheetSize.content,
  builder: (_) =>
      AiShapeSheet(request: request, style: style, canInsert: canInsert),
);

bool _handsBack(AiProblem p) =>
    p == AiProblem.needsPlus ||
    p == AiProblem.limitReached ||
    p == AiProblem.signedOut;

class AiShapeSheet extends StatefulWidget {
  const AiShapeSheet({
    super.key,
    required this.request,
    required this.style,
    required this.canInsert,
  });

  final AiRequest request;

  final StyleTheme style;

  final bool canInsert;

  @override
  State<AiShapeSheet> createState() => _AiShapeSheetState();
}

class _AiShapeSheetState extends State<AiShapeSheet> {
  final TextEditingController _prompt = TextEditingController();
  final TextEditingController _name = TextEditingController();
  AiCancel? _running;
  AiProblem? _problem;

  ({CustomShapeSpec spec, ShapeDef def})? _shape;
  int? _remaining;

  @override
  void initState() {
    super.initState();
    _prompt.addListener(() => setState(() {}));
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _running?.cancel();
    _prompt.dispose();
    _name.dispose();
    super.dispose();
  }

  String get _text => _prompt.text.trim();

  bool get _canSend => _running == null && _text.isNotEmpty;

  Future<void> _send() async {
    if (!_canSend) return;
    FocusScope.of(context).unfocus();
    final cancel = AiCancel();
    setState(() {
      _running = cancel;
      _problem = null;
    });
    final outcome = await widget.request.run(_text, cancel);
    if (!mounted) return;
    setState(() => _running = null);
    switch (outcome) {
      case AiCancelled():
        break;
      case AiAnswer(:final data, :final remaining):
        final spec = parseAiShape(
          data,
          fallbackName: shapeNameFromPrompt(_text),
        );
        if (spec == null) {
          setState(() => _problem = AiProblem.badAnswer);
          return;
        }
        final id = customShapeIdOf(assetIdOf(spec.encode()));
        setState(() {
          _shape = (spec: spec, def: spec.toShapeDef(id));
          _remaining = remaining;
          _name.text = spec.name;
        });
      case AiFailed(:final problem) when _handsBack(problem):
        Navigator.of(context).pop(AiShapeFailed(problem));
      case AiFailed(:final problem):
        setState(() => _problem = problem);
    }
  }

  void _stop() => _running?.cancel();

  void _close() {
    _running?.cancel();
    closeRouteOf(context);
  }

  void _again() => setState(() {
    _shape = null;
    _problem = null;
  });

  void _keep({required bool insert}) {
    final shape = _shape;
    if (shape == null) return;
    final name = _name.text.trim();
    Navigator.of(context).pop(
      AiShapeKept(
        spec: shape.spec,
        name: name.isEmpty ? shape.spec.name : name,
        insert: insert,
        remaining: _remaining,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final shape = _shape;
    final (body, buttons) = shape == null
        ? _describing(context, l)
        : _previewing(context, l, shape.def);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(title: l.aiShapeTitle, onClose: _close),
          Flexible(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  BoardSpace.l,
                  BoardSpace.xs,
                  BoardSpace.l,
                  BoardSpace.m,
                ),
                child: body,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.l,
              0,
              BoardSpace.l,
              BoardSpace.s,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: buttons,
            ),
          ),
        ],
      ),
    );
  }

  (Widget, List<Widget>) _describing(BuildContext context, AppL10n l) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final busy = _running != null;
    final problem = _problem;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardTextField(
          key: const ValueKey('aiShape:prompt'),
          controller: _prompt,
          label: l.aiShapePromptLabel,
          placeholder: l.aiShapePromptHint,
          enabled: !busy,
          autofocus: true,
          maxLines: 4,
          minLines: 2,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            LengthLimitingTextInputFormatter(AiClient.maxPromptChars),
          ],
        ),
        if (busy) ...[
          const SizedBox(height: BoardSpace.m),
          Text(
            l.aiWorking,
            key: const ValueKey('aiShape:working'),
            style: type.callout.copyWith(color: t.textMuted),
          ),
        ],
        if (problem != null && !busy) ...[
          const SizedBox(height: BoardSpace.m),
          Text(
            describeAiProblem(l, problem),
            key: const ValueKey('aiShape:problem'),
            style: type.callout.copyWith(color: t.danger),
          ),
        ],
        const SizedBox(height: BoardSpace.m),
        AiActionsLeft(load: widget.request.actionsLeft),
        Text(
          l.aiPrivacyNote(AppBrand.displayName),
          style: type.caption.copyWith(color: t.textFaint),
        ),
      ],
    );
    final buttons = [
      BoardButton(
        key: const ValueKey('aiShape:send'),
        label: problem != null ? l.aiTryAgain : l.aiShapeAction,
        icon: LucideIcons.sparkles,
        expand: true,
        busy: busy,
        onPressed: _canSend ? () => unawaited(_send()) : null,
      ),
      Opacity(
        opacity: busy ? 1 : 0,
        child: BoardButton(
          key: const ValueKey('aiShape:cancel'),
          label: l.dialogCancel,
          style: BoardButtonStyle.plain,
          size: BoardButtonSize.medium,
          onPressed: busy ? _stop : null,
        ),
      ),
    ];
    return (body, buttons);
  }

  (Widget, List<Widget>) _previewing(
    BuildContext context,
    AppL10n l,
    ShapeDef def,
  ) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            key: const ValueKey('aiShape:preview'),
            width: 168,
            height: 168,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(BoardRadii.of(context).card),
              border: Border.all(color: t.border),
            ),
            child: ShapeThumbnail(def: def, style: widget.style, side: 136),
          ),
        ),
        const SizedBox(height: BoardSpace.m),
        BoardTextField(
          key: const ValueKey('aiShape:name'),
          controller: _name,
          label: l.aiShapeNameLabel,
          inputFormatters: [
            LengthLimitingTextInputFormatter(CustomShapeLimits.maxName),
          ],
        ),
        const SizedBox(height: BoardSpace.s),
        Text(
          l.aiShapePreviewNote,
          style: type.caption.copyWith(color: t.textFaint),
        ),
      ],
    );
    final buttons = [
      if (widget.canInsert) ...[
        BoardButton(
          key: const ValueKey('aiShape:addInsert'),
          label: l.aiShapeAddInsert,
          icon: LucideIcons.plus,
          expand: true,
          onPressed: () => _keep(insert: true),
        ),
        const SizedBox(height: BoardSpace.xs),
      ],
      BoardButton(
        key: const ValueKey('aiShape:add'),
        label: l.aiShapeAdd,
        icon: widget.canInsert ? null : LucideIcons.plus,
        style: widget.canInsert
            ? BoardButtonStyle.tinted
            : BoardButtonStyle.prominent,
        expand: true,
        onPressed: () => _keep(insert: false),
      ),
      BoardButton(
        key: const ValueKey('aiShape:again'),
        label: l.aiShapeAgain,
        style: BoardButtonStyle.plain,
        size: BoardButtonSize.medium,
        onPressed: _again,
      ),
    ];
    return (body, buttons);
  }
}
