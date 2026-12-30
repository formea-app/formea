import 'dart:typed_data';

import 'package:board_app/audio/audio_deck.dart';
import 'package:board_app/audio/sound_device.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);

  late ManualClock clock;
  late FakeSoundDevice device;
  late ShellController shell;
  late AudioDeck deck;

  setUp(() async {
    clock = ManualClock(DateTime.utc(2026, 12, 12, 15));
    device = FakeSoundDevice();
    shell = ShellController(await memoryServices(clock: clock, sound: device));
    deck = shell.services.audio;
  });
  tearDown(() => shell.dispose());

  List<PageRecording> recordingsOf(DocumentSession s) =>
      s.document.pages.expand((p) => p.recordings).toList();

  test('a recording is kept with its page, with its length and its start, '
      'and one undo takes it away', () async {
    final s = shell.quickPage();
    var ticks = 0;
    deck.addListener(() => ticks++);

    expect(await deck.start(s), RecordStart.started);
    expect(deck.isRecordingIn(s), isTrue);
    clock.advance(const Duration(seconds: 3, milliseconds: 500));
    expect(deck.elapsed, const Duration(seconds: 3, milliseconds: 500));
    expect(ticks, 4);

    expect(await deck.stop(), isTrue);
    expect(deck.isRecording, isFalse);
    final r = s.document.pages.single.recordings.single;
    expect(r.durationMs, 3500);
    expect(
      r.startedAtMs,
      DateTime.utc(2026, 12, 12, 15).millisecondsSinceEpoch,
    );
    expect(r.asset, assetIdOf(Uint8List.fromList(const [1, 2, 3, 4, 5])));
    expect(s.assets[r.asset]!.mime, 'audio/mp4');
    expect(s.usedAssets().keys, contains(r.asset));

    s.controller.undo();
    expect(recordingsOf(s), isEmpty);
    s.controller.redo();
    expect(recordingsOf(s), hasLength(1));
    final after = ticks;
    clock.advance(const Duration(seconds: 5));
    expect(ticks, after);
  });

  test('the recording stays on the page where it started', () async {
    final s = shell.quickPage();
    final first = s.controller.pageId;
    await deck.start(s);
    s.controller.run('page.add');
    expect(s.controller.pageId, isNot(first));
    clock.advance(const Duration(seconds: 1));
    await deck.stop();
    final page = s.document.node(first)! as PageNode;
    expect(page.recordings, hasLength(1));
    expect(recordingsOf(s), hasLength(1));
  });

  test('a refused microphone records nothing', () async {
    final s = shell.quickPage();
    device.startAnswer = RecordStart.denied;
    expect(await deck.start(s), RecordStart.denied);
    expect(deck.isRecording, isFalse);
    expect(await deck.stop(), isFalse);
    expect(recordingsOf(s), isEmpty);
  });

  test(
    'only one recording runs at a time, and an empty one is not kept',
    () async {
      final s = shell.quickPage();
      await deck.start(s);
      expect(await deck.start(s), RecordStart.busy);
      device.nextSound = Uint8List(0);
      expect(await deck.stop(), isFalse);
      expect(recordingsOf(s), isEmpty);
    },
  );

  test('closing the document stops the recording and keeps it', () async {
    final s = shell.quickPage();
    final id = s.controller.pageId;
    await deck.start(s);
    clock.advance(const Duration(seconds: 2));
    expect(await shell.close(s), isTrue);
    expect(device.recording, isFalse);
    expect(deck.isRecording, isFalse);
    expect((s.document.node(id)! as PageNode).recordings, hasLength(1));

    final entry = shell.services.library.documents.single;
    final again = (await shell.openLibraryDocument(entry.id))!;
    final r = (again.document.node(id)! as PageNode).recordings.single;
    expect(r.durationMs, 2000);
    expect(again.assets[r.asset]!.bytes, [1, 2, 3, 4, 5]);
  });

  test('play, pause and resume, seek, and the end of the sound', () async {
    final s = shell.quickPage();
    await deck.start(s);
    clock.advance(const Duration(seconds: 5));
    await deck.stop();
    final r = recordingsOf(s).single;
    device.calls.clear();

    await deck.toggle(s, r);
    expect(deck.playingIn(s), r.asset);
    expect(deck.isPaused, isFalse);
    device.reportPosition(1200);
    expect(deck.positionMs, 1200);

    await deck.toggle(s, r);
    expect(deck.isPaused, isTrue);
    await deck.toggle(s, r);
    expect(deck.isPaused, isFalse);
    await deck.seek(3000);
    expect(deck.positionMs, 3000);
    expect(device.calls, [
      'stopPlayback',
      'play:${r.asset}',
      'pause',
      'resume',
      'seek:3000',
    ]);

    device.reportCompleted();
    expect(deck.playingIn(s), isNull);
    expect(deck.positionMs, 0);
  });

  test(
    'recording silences the player, and nothing plays while recording',
    () async {
      final s = shell.quickPage();
      await deck.start(s);
      clock.advance(const Duration(seconds: 1));
      await deck.stop();
      final r = recordingsOf(s).single;
      await deck.toggle(s, r);
      expect(deck.playingIn(s), r.asset);

      device.nextSound = Uint8List.fromList(const [9, 9, 9]);
      await deck.start(s);
      expect(deck.playingIn(s), isNull);
      device.calls.clear();
      await deck.toggle(s, r);
      expect(device.calls, isEmpty);
      await deck.stop();
      expect(recordingsOf(s), hasLength(2));
    },
  );
}
