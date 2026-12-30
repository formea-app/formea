library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import 'feedback_client.dart';

Future<bool> showFeedbackSheet(
  BuildContext context,
  FeedbackClient client,
) async {
  final sent = await showBoardSheet<bool>(
    context: context,
    size: BoardSheetSize.content,
    builder: (_) => FeedbackSheet(client: client),
  );
  return sent ?? false;
}

class FeedbackSheet extends StatefulWidget {
  const FeedbackSheet({super.key, required this.client});

  final FeedbackClient client;

  @override
  State<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<FeedbackSheet> {
  final TextEditingController _text = TextEditingController();
  FeedbackKind _kind = FeedbackKind.bug;
  bool _busy = false;
  FeedbackProblem? _problem;

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  Future<void> _send() async {
    if (_busy || !FeedbackClient.canSend(_text.text)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _problem = null;
    });
    final problem = await widget.client.send(
      kind: _kind,
      text: _text.text,
      locale: Localizations.localeOf(context).toLanguageTag(),
    );
    if (!mounted) return;
    if (problem == null) {
      final l = AppL10n.of(context);
      final host = BoardNoticeHost.of(context);
      Navigator.of(context).pop(true);
      unawaited(
        host.show(message: l.feedbackThanks, icon: LucideIcons.circleCheck),
      );
      return;
    }
    setState(() {
      _busy = false;
      _problem = problem;
    });
  }

  String _describe(AppL10n l, FeedbackProblem p) => switch (p) {
    FeedbackProblem.badText => l.feedbackErrorText,
    FeedbackProblem.slowDown => l.feedbackErrorSlowDown,
    FeedbackProblem.unavailable => l.feedbackErrorUnavailable,
    FeedbackProblem.network => l.feedbackErrorNetwork,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final length = FeedbackClient.lengthOf(_text.text);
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
          BoardSegmented<FeedbackKind>(
            key: const ValueKey('feedback:kind'),
            semanticLabel: l.feedbackKindLabel,
            segments: [
              Segment(FeedbackKind.bug, l.feedbackKindBug),
              Segment(FeedbackKind.idea, l.feedbackKindIdea),
              Segment(FeedbackKind.other, l.feedbackKindOther),
            ],
            selected: _kind,
            onChanged: _busy ? (_) {} : (v) => setState(() => _kind = v),
          ),
          const SizedBox(height: BoardSpace.m),
          BoardTextField(
            key: const ValueKey('feedback:text'),
            controller: _text,
            label: l.feedbackTextLabel,
            placeholder: switch (_kind) {
              FeedbackKind.bug => l.feedbackPlaceholderBug,
              FeedbackKind.idea => l.feedbackPlaceholderIdea,
              FeedbackKind.other => l.feedbackPlaceholderOther,
            },
            enabled: !_busy,
            clearButton: false,
            minLines: 5,
            maxLines: 10,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: const [_MaxCodePoints(FeedbackClient.maxChars)],
          ),
          const SizedBox(height: BoardSpace.xs),
          Text(
            l.feedbackCount(length, FeedbackClient.maxChars),
            key: const ValueKey('feedback:count'),
            textAlign: TextAlign.end,
            style: type.footnote.copyWith(color: t.textMuted),
          ),
          if (problem != null) ...[
            const SizedBox(height: BoardSpace.s),
            Text(
              _describe(l, problem),
              key: const ValueKey('feedback:error'),
              style: type.callout.copyWith(color: t.danger),
            ),
          ],
          const SizedBox(height: BoardSpace.s),
          Text(
            widget.client.account.isSignedIn
                ? l.feedbackSentAlongSignedIn
                : l.feedbackSentAlong,
            key: const ValueKey('feedback:sentAlong'),
            style: type.footnote.copyWith(color: t.textMuted),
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
          BoardSheetHeader(
            title: l.feedbackTitle,
            onClose: _busy ? null : () => closeRouteOf(context),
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
              key: const ValueKey('feedback:send'),
              label: problem == null ? l.feedbackSend : l.feedbackRetry,
              expand: true,
              busy: _busy,
              onPressed: !_busy && FeedbackClient.canSend(_text.text)
                  ? () => unawaited(_send())
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

final class _MaxCodePoints extends TextInputFormatter {
  const _MaxCodePoints(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.runes.length <= max) return newValue;
    if (oldValue.text.runes.length < max) {
      final kept = String.fromCharCodes(newValue.text.runes.take(max));
      return TextEditingValue(
        text: kept,
        selection: TextSelection.collapsed(offset: kept.length),
      );
    }
    return oldValue;
  }
}
