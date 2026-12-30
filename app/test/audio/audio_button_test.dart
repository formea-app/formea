import 'package:board_app/audio/audio_button.dart';
import 'package:board_app/audio/sound_device.dart';
import 'package:board_app/l10n/app_languages.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

const _open = ValueKey('audio:open');
const _record = ValueKey('audio:record');
const _stop = ValueKey('audio:stop');

List<PageRecording> _recordings(DocumentSession s) =>
    s.document.pages.expand((p) => p.recordings).toList();

void main() {
  test('the clock of a sound reads m:ss, and h:mm:ss past the hour', () {
    expect(formatSoundClock(0), '0:00');
    expect(formatSoundClock(65000), '1:05');
    expect(formatSoundClock(3723000), '1:02:03');
    expect(formatSoundClock(-5), '0:00');
  });

  for (final width in [320.0, 360.0, 800.0, 1400.0]) {
    for (final language in testLanguages) {
      testWidgets('record, stop, play and delete ($width, $language)', (
        tester,
      ) async {
        final clock = ManualClock(DateTime.utc(2026, 12, 12, 15));
        final device = FakeSoundDevice();
        final services = await memoryServices(clock: clock, sound: device);
        final shell = await pumpApp(
          tester,
          services,
          width: width,
          language: language,
        );
        final s = shell.quickPage();
        await frames(tester, 8);
        final l = lookupAppL10n(localeOfLanguage(language));

        final phone = width < 700;
        Future<void> openPanel() async {
          if (phone) {
            await tester.tap(find.byKey(const ValueKey('workspace:actions')));
            await frames(tester, 8);
            await tester.tap(find.byKey(const ValueKey('document:recordings')));
          } else {
            await tester.tap(find.byKey(_open));
          }
          await frames(tester, 8);
        }

        expect(find.byKey(_open), phone ? findsNothing : findsOneWidget);
        await openPanel();
        expect(find.text(l.audioTitle), findsWidgets);
        expect(find.text(l.audioEmpty), findsOneWidget);
        expect(overflowingFlexes(tester), isEmpty);

        await tester.tap(find.byKey(_record));
        await frames(tester, 8);
        expect(find.byKey(_record), findsNothing);
        expect(device.recording, isTrue);
        expect(find.byKey(_stop), findsOneWidget);
        expect(
          find.byKey(const ValueKey('workspace:actions')),
          phone ? findsNothing : findsOneWidget,
        );
        final shown = phone ? findsNothing : findsOneWidget;
        expect(find.text('0:00'), shown);
        clock.advance(const Duration(seconds: 65));
        await tester.pump();
        expect(find.text('1:05'), shown);
        expect(overflowingFlexes(tester), isEmpty);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(_stop));
        await frames(tester, 8);
        expect(find.byKey(_stop), findsNothing);
        expect(_recordings(s), hasLength(1));
        expect(find.text(l.audioSaved), findsOneWidget);

        await tester.pump(const Duration(seconds: 6));
        await frames(tester, 8);

        final r = _recordings(s).single;
        await openPanel();
        expect(find.byKey(ValueKey('audio:row:${r.asset}')), findsOneWidget);
        expect(find.text('1:05'), findsOneWidget);

        await tester.tap(find.byKey(ValueKey('audio:play:${r.asset}')));
        await frames(tester, 4);
        device.reportPosition(5000);
        await tester.pump();
        expect(find.text('0:05 / 1:05'), findsOneWidget);
        expect(find.byKey(ValueKey('audio:seek:${r.asset}')), findsOneWidget);
        expect(overflowingFlexes(tester), isEmpty);

        await tester.tap(find.byKey(ValueKey('audio:delete:${r.asset}')));
        await frames(tester, 4);
        expect(_recordings(s), isEmpty);
        expect(device.calls.last, 'stopPlayback');
        expect(find.byKey(ValueKey('audio:row:${r.asset}')), findsNothing);
        s.controller.undo();
        await frames(tester, 4);
        expect(find.byKey(ValueKey('audio:row:${r.asset}')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a refused microphone says how to allow it', (tester) async {
    final device = FakeSoundDevice()..startAnswer = RecordStart.denied;
    final shell = await pumpApp(
      tester,
      await memoryServices(sound: device),
      width: 360,
    );
    final s = shell.quickPage();
    await frames(tester, 8);
    await tester.tap(find.byKey(const ValueKey('workspace:actions')));
    await frames(tester, 8);
    await tester.tap(find.byKey(const ValueKey('document:recordings')));
    await frames(tester, 8);
    await tester.tap(find.byKey(_record));
    await frames(tester, 8);
    expect(find.byKey(_stop), findsNothing);
    expect(
      find.text('Allow the microphone in the system settings to record.'),
      findsOneWidget,
    );
    expect(_recordings(s), isEmpty);
  });

  testWidgets('no microphone button where it could do nothing', (tester) async {
    final device = FakeSoundDevice()..canRecord = false;
    final shell = await pumpApp(tester, await memoryServices(sound: device));
    shell.quickPage();
    await frames(tester, 8);
    expect(find.byKey(_open), findsNothing);
    await tester.tap(find.byKey(const ValueKey('workspace:actions')));
    await frames(tester, 8);
    expect(find.byKey(const ValueKey('document:recordings')), findsNothing);
  });

  testWidgets('never on a board: recordings belong to notebook pages', (
    tester,
  ) async {
    final shell = await pumpApp(
      tester,
      await memoryServices(sound: FakeSoundDevice()),
    );
    shell.newDocument(profile: BoardProfile.board);
    await frames(tester, 8);
    expect(find.byKey(_open), findsNothing);
  });
}
