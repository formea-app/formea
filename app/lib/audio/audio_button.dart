library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import '../session/document_session.dart';
import 'audio_deck.dart';
import 'sound_device.dart';

String formatSoundClock(int ms) {
  final total = (ms < 0 ? 0 : ms) ~/ 1000;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = (total % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

List<PageRecording> _recordingsOf(EditorController c) {
  final page = c.document.node(c.pageId);
  return page is PageNode ? page.recordings : const [];
}

bool hasAudioPanel(AudioDeck deck, DocumentSession session) =>
    deck.canRecord || _recordingsOf(session.controller).isNotEmpty;

Future<void> _record(
  BuildContext context,
  AudioDeck deck,
  DocumentSession session,
) async {
  final l = AppL10n.of(context);
  final host = BoardNoticeHost.of(context);
  final outcome = await deck.start(session);
  final message = switch (outcome) {
    RecordStart.denied => l.audioDenied,
    RecordStart.unavailable => l.audioUnavailable,
    RecordStart.started || RecordStart.busy => null,
  };
  if (message != null) {
    unawaited(host.show(message: message, icon: LucideIcons.micOff));
  }
}

void showAudioPanel(
  BuildContext anchorContext,
  AudioDeck deck,
  DocumentSession session,
) {
  showBoardPopover<void>(
    context: anchorContext,
    anchor: anchorRectOf(anchorContext),
    builder: (popover) => AudioPanel(
      deck: deck,
      session: session,
      onRecord: () {
        closeRouteOf(popover);
        if (anchorContext.mounted) {
          unawaited(_record(anchorContext, deck, session));
        }
      },
    ),
  );
}

class AudioBarButton extends StatelessWidget {
  const AudioBarButton({
    super.key,
    required this.deck,
    required this.session,
    this.compact = false,
  });

  final AudioDeck deck;

  final DocumentSession session;

  final bool compact;

  Future<void> _stop(BuildContext context) async {
    final message = AppL10n.of(context).audioSaved;
    final host = BoardNoticeHost.of(context);
    if (await deck.stop()) {
      unawaited(host.show(message: message, icon: LucideIcons.mic));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: deck,
    builder: (context, _) => EditorBuilder(
      controller: session.controller,
      flags: EditorChange.document | EditorChange.page,
      builder: (context, c, _) {
        final l = AppL10n.of(context);
        final t = BoardTheme.of(context);
        if (deck.isRecordingIn(session)) {
          if (compact) {
            return ChromeButton(
              key: const ValueKey('audio:stop'),
              tooltip: l.audioStop,
              icon: LucideIcons.circleStop,
              round: true,
              foreground: t.danger,
              onPressed: () => unawaited(_stop(context)),
            );
          }
          return ChromeButton(
            key: const ValueKey('audio:stop'),
            tooltip: l.audioStop,
            fitContent: true,
            round: true,
            foreground: t.danger,
            onPressed: () => unawaited(_stop(context)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.circleStop, size: 18, color: t.danger),
                  const SizedBox(width: BoardSpace.xs),
                  Text(
                    formatSoundClock(deck.elapsed.inMilliseconds),
                    maxLines: 1,
                    style: BoardType.of(context).headline.copyWith(
                      color: t.danger,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        if (compact || !hasAudioPanel(deck, session)) {
          return const SizedBox.shrink();
        }
        final count = _recordingsOf(c).length;
        return Builder(
          builder: (b) => ChromeButton(
            key: const ValueKey('audio:open'),
            tooltip: l.audioTitle,
            icon: LucideIcons.mic,
            round: true,
            foreground: count > 0 ? t.accent : null,
            onPressed: () => showAudioPanel(b, deck, session),
          ),
        );
      },
    ),
  );
}

class AudioPanel extends StatelessWidget {
  const AudioPanel({
    super.key,
    required this.deck,
    required this.session,
    required this.onRecord,
  });

  final AudioDeck deck;

  final DocumentSession session;

  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return PopoverSurface(
      padding: const EdgeInsets.all(BoardSpace.m),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320, maxHeight: 420),
        child: ListenableBuilder(
          listenable: deck,
          builder: (context, _) => EditorBuilder(
            controller: session.controller,
            flags: EditorChange.document | EditorChange.page,
            builder: (context, c, _) {
              final rows = _recordingsOf(c);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.audioTitle, style: type.headline),
                  const SizedBox(height: BoardSpace.s),
                  if (deck.canRecord) ...[
                    BoardButton(
                      key: const ValueKey('audio:record'),
                      label: l.audioRecord,
                      icon: LucideIcons.mic,
                      expand: true,
                      onPressed: deck.isRecording ? null : onRecord,
                    ),
                    const SizedBox(height: BoardSpace.xs),
                    Text(
                      l.audioHint,
                      textAlign: TextAlign.center,
                      style: type.footnote.copyWith(color: t.textMuted),
                    ),
                  ] else
                    Text(
                      l.audioUnavailable,
                      style: type.footnote.copyWith(color: t.textMuted),
                    ),
                  const SizedBox(height: BoardSpace.s),
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: BoardSpace.s,
                      ),
                      child: Text(
                        l.audioEmpty,
                        textAlign: TextAlign.center,
                        style: type.subhead.copyWith(color: t.textMuted),
                      ),
                    )
                  else
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final r in rows)
                              _RecordingRow(
                                key: ValueKey('audio:row:${r.asset}'),
                                deck: deck,
                                session: session,
                                recording: r,
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RecordingRow extends StatelessWidget {
  const _RecordingRow({
    super.key,
    required this.deck,
    required this.session,
    required this.recording,
  });

  final AudioDeck deck;
  final DocumentSession session;
  final PageRecording recording;

  Future<void> _delete() async {
    if (deck.playingIn(session) == recording.asset) await deck.stopPlayback();
    if (session.isClosed) return;
    final c = session.controller;
    removePageRecording(c, c.pageId, recording.asset);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final current = deck.playingIn(session) == recording.asset;
    final playing = current && !deck.isPaused;
    final length = recording.durationMs <= 0 ? 1 : recording.durationMs;
    final at = DateTime.fromMillisecondsSinceEpoch(
      recording.startedAtMs,
      isUtc: true,
    ).toLocal();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final when = DateFormat.MMMd(locale).add_jm().format(at);
    final position = current ? deck.positionMs.clamp(0, length) : 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ChromeButton(
              key: ValueKey('audio:play:${recording.asset}'),
              tooltip: playing ? l.audioPause : l.audioPlay,
              icon: playing ? LucideIcons.pause : LucideIcons.play,
              round: true,
              foreground: t.accent,
              onPressed: deck.isRecording
                  ? null
                  : () => unawaited(deck.toggle(session, recording)),
            ),
            const SizedBox(width: BoardSpace.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    when,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.subhead,
                  ),
                  Text(
                    current
                        ? '${formatSoundClock(position)} / '
                              '${formatSoundClock(recording.durationMs)}'
                        : formatSoundClock(recording.durationMs),
                    maxLines: 1,
                    style: type.footnote.copyWith(
                      color: t.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            ChromeButton(
              key: ValueKey('audio:delete:${recording.asset}'),
              tooltip: l.audioDelete,
              icon: LucideIcons.trash2,
              round: true,
              danger: true,
              onPressed: () => unawaited(_delete()),
            ),
          ],
        ),
        if (current)
          BoardSlider(
            key: ValueKey('audio:seek:${recording.asset}'),
            value: position.toDouble(),
            max: length.toDouble(),
            semanticLabel: l.audioPosition,
            onChanged: (v) => unawaited(deck.seek(v.round())),
          ),
      ],
    );
  }
}
