library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../shell/notices.dart' show describeAiProblem;
import '../shell/shell_controller.dart' show AiDraft, AiRequest;
import 'ai_actions_left.dart';
import 'ai_client.dart';

Future<AiOutcome?> showAiSheet(BuildContext context, AiRequest request) =>
    showBoardSheet<AiOutcome>(
      context: context,
      size: BoardSheetSize.content,
      builder: (_) => AiSheet(request: request),
    );

bool _handsBack(AiProblem p) =>
    p == AiProblem.needsPlus ||
    p == AiProblem.limitReached ||
    p == AiProblem.signedOut;

class AiSheet extends StatefulWidget {
  const AiSheet({super.key, required this.request});

  final AiRequest request;

  @override
  State<AiSheet> createState() => _AiSheetState();
}

class _AiSheetState extends State<AiSheet> {
  final TextEditingController _prompt = TextEditingController();
  AiDraft? _draft;
  bool _preparing = false;
  AiCancel? _running;
  AiProblem? _problem;

  AiKind get _kind => widget.request.kind;

  @override
  void initState() {
    super.initState();
    _prompt.addListener(() => setState(() {}));
    final prepare = widget.request.prepare;
    if (prepare != null) {
      _preparing = true;
      unawaited(
        prepare().then<void>(
          (d) {
            if (mounted) {
              setState(() {
                _draft = d;
                _preparing = false;
              });
            }
          },
          onError: (Object _) {
            if (mounted) {
              setState(() {
                _draft = (prompt: '', blocks: 0);
                _preparing = false;
              });
            }
          },
        ),
      );
    }
  }

  @override
  void dispose() {
    _running?.cancel();
    _prompt.dispose();
    super.dispose();
  }

  String get _text => switch (_kind) {
    AiKind.create || AiKind.shape => _prompt.text.trim(),
    _ => _draft?.prompt ?? '',
  };

  bool get _canSend => _running == null && !_preparing && _text.isNotEmpty;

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
      case AiAnswer():
        Navigator.of(context).pop(outcome);
      case AiFailed(:final problem) when _handsBack(problem):
        Navigator.of(context).pop(outcome);
      case AiFailed(:final problem):
        setState(() => _problem = problem);
    }
  }

  void _stop() => _running?.cancel();

  void _close() {
    _running?.cancel();
    closeRouteOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final busy = _running != null;
    final (title, action) = switch (_kind) {
      AiKind.create => (l.aiCreateTitle, l.aiCreateAction),
      AiKind.organize => (l.aiOrganizeTitle, l.aiOrganizeAction),
      AiKind.complete => (l.aiCompleteTitle, l.aiCompleteAction),
      AiKind.shape => (l.aiShapeTitle, l.aiShapeAction),
    };
    final draft = _draft;
    final Widget what = switch (_kind) {
      AiKind.create || AiKind.shape => BoardTextField(
        key: const ValueKey('ai:prompt'),
        controller: _prompt,
        label: l.aiCreatePromptLabel,
        placeholder: l.aiCreatePromptHint,
        enabled: !busy,
        autofocus: true,
        maxLines: 6,
        minLines: 3,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          LengthLimitingTextInputFormatter(AiClient.maxPromptChars),
        ],
      ),
      _ when _preparing => Row(
        children: [
          const CupertinoActivityIndicator(),
          const SizedBox(width: BoardSpace.s),
          Expanded(
            child: Text(
              l.aiPreparing,
              style: type.callout.copyWith(color: t.textMuted),
            ),
          ),
        ],
      ),
      AiKind.organize => Text(
        draft == null || draft.blocks == 0
            ? l.aiNothingToOrganize
            : l.aiOrganizeSummary(draft.blocks),
        key: const ValueKey('ai:summary'),
        style: type.callout.copyWith(color: t.text),
      ),
      AiKind.complete => Text(
        _text.isEmpty ? l.aiNothingToComplete : l.aiCompleteSummary,
        key: const ValueKey('ai:summary'),
        style: type.callout.copyWith(color: t.text),
      ),
    };
    final problem = _problem;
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
          what,
          if (busy) ...[
            const SizedBox(height: BoardSpace.m),
            Text(
              l.aiWorking,
              key: const ValueKey('ai:working'),
              style: type.callout.copyWith(color: t.textMuted),
            ),
          ],
          if (problem != null && !busy) ...[
            const SizedBox(height: BoardSpace.m),
            Text(
              describeAiProblem(l, problem),
              key: const ValueKey('ai:problem'),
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
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(title: title, onClose: _close),
          Flexible(child: SingleChildScrollView(child: body)),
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
              children: [
                BoardButton(
                  key: const ValueKey('ai:send'),
                  label: problem != null ? l.aiTryAgain : action,
                  icon: LucideIcons.sparkles,
                  expand: true,
                  busy: busy,
                  onPressed: _canSend ? () => unawaited(_send()) : null,
                ),
                Opacity(
                  opacity: busy ? 1 : 0,
                  child: BoardButton(
                    key: const ValueKey('ai:cancel'),
                    label: l.dialogCancel,
                    style: BoardButtonStyle.plain,
                    size: BoardButtonSize.medium,
                    onPressed: busy ? _stop : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
