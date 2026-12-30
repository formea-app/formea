import 'dart:convert';

import 'package:board_app/storage/settings_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart' show ColorValue, InkBrush;
import 'package:board_editor/board_editor.dart'
    show BrushInk, EraserChoice, EraserSize, InkMemory;
import 'package:flutter_test/flutter_test.dart';

const _path = '/support/settings.json';

void main() {
  test('the welcome is unseen on a new install and seen for good once '
      'written', () async {
    final fs = MemoryStorageFs();
    final first = await SettingsStore.open(fs, _path);
    expect(first.value.welcomeSeen, isFalse);
    await first.update((s) => s.copyWith(welcomeSeen: true));
    expect(first.value.welcomeSeen, isTrue);

    final second = await SettingsStore.open(fs, _path);
    expect(second.value.welcomeSeen, isTrue);
    await second.update((s) => s.copyWith(penOnlyDrawing: false));
    expect((await SettingsStore.open(fs, _path)).value.welcomeSeen, isTrue);
  });

  test('a file without the flag, or with a wrong one, reads as unseen', () {
    expect(AppSettings.fromJson({'theme': 'dark'}).welcomeSeen, isFalse);
    expect(AppSettings.fromJson({'welcomeSeen': 'yes'}).welcomeSeen, isFalse);
    expect(AppSettings.fromJson({'welcomeSeen': true}).welcomeSeen, isTrue);
    expect(AppSettings.fromJson('broken').welcomeSeen, isFalse);
    final json = jsonDecode(
      jsonEncode(const AppSettings(welcomeSeen: true).toJson()),
    );
    expect(AppSettings.fromJson(json).welcomeSeen, isTrue);
  });

  test('closing the cloud copy card is remembered for good, apart from the '
      'welcome', () async {
    final fs = MemoryStorageFs();
    final first = await SettingsStore.open(fs, _path);
    expect(first.value.backupNudgeDismissed, isFalse);
    await first.update((s) => s.copyWith(backupNudgeDismissed: true));
    expect(first.value.welcomeSeen, isFalse);

    final second = await SettingsStore.open(fs, _path);
    expect(second.value.backupNudgeDismissed, isTrue);
    await second.update((s) => s.copyWith(welcomeSeen: true));
    final third = (await SettingsStore.open(fs, _path)).value;
    expect(third.backupNudgeDismissed, isTrue);
    expect(third.welcomeSeen, isTrue);

    expect(
      AppSettings.fromJson({'welcomeSeen': true}).backupNudgeDismissed,
      isFalse,
    );
    expect(
      AppSettings.fromJson({'backupNudgeDismissed': 1}).backupNudgeDismissed,
      isFalse,
    );
  });

  test('the pen is the same one after a restart', () async {
    const blue = InkMemory(
      brush: InkBrush.marker,
      brushes: {
        InkBrush.marker: BrushInk(color: ColorValue(0xFF2F6FED), size: 8),
      },
    );
    final fs = MemoryStorageFs();
    final first = await SettingsStore.open(fs, _path);
    expect(first.value.ink, const InkMemory());
    final one = first.update((s) => s.copyWith(ink: blue));
    final two = first.update((s) => s.copyWith(welcomeSeen: true));
    await Future.wait([one, two]);
    final second = (await SettingsStore.open(fs, _path)).value;
    expect(second.ink, blue);
    expect(second.welcomeSeen, isTrue);
    expect(AppSettings.fromJson({'theme': 'dark'}).ink, const InkMemory());
    expect(AppSettings.fromJson({'ink': 3}).ink, const InkMemory());
  });

  test('the eraser rubs the same way after a restart', () async {
    const mine = EraserChoice(size: EraserSize.small, wholeStrokes: true);
    final fs = MemoryStorageFs();
    final first = await SettingsStore.open(fs, _path);
    expect(first.value.eraser, const EraserChoice());
    await first.update((s) => s.copyWith(eraser: mine));
    expect((await SettingsStore.open(fs, _path)).value.eraser, mine);
    expect(AppSettings.fromJson({'eraser': 3}).eraser, const EraserChoice());
  });

  test('draw and hold is on until it is turned off, and stays off', () async {
    final fs = MemoryStorageFs();
    final first = await SettingsStore.open(fs, _path);
    expect(first.value.drawAndHold, isTrue);
    await first.update((s) => s.copyWith(drawAndHold: false));
    final second = await SettingsStore.open(fs, _path);
    expect(second.value.drawAndHold, isFalse);
    await second.update((s) => s.copyWith(welcomeSeen: true));
    expect((await SettingsStore.open(fs, _path)).value.drawAndHold, isFalse);
    expect(AppSettings.fromJson({'theme': 'dark'}).drawAndHold, isTrue);
    expect(AppSettings.fromJson({'theme': 'dark'}).restHand, isFalse);
    const rests = AppSettings(restHand: true);
    expect(AppSettings.fromJson(rests.toJson()).restHand, isTrue);
  });

  test(
    'scribble to erase is on until it is turned off, and stays off',
    () async {
      final fs = MemoryStorageFs();
      final first = await SettingsStore.open(fs, _path);
      expect(first.value.scribbleErases, isTrue);
      await first.update((s) => s.copyWith(scribbleErases: false));
      expect(
        (await SettingsStore.open(fs, _path)).value.scribbleErases,
        isFalse,
      );
      expect(AppSettings.fromJson({'theme': 'dark'}).scribbleErases, isTrue);
    },
  );

  test('exported pictures carry no document until it is turned on, and it '
      'stays on', () async {
    final fs = MemoryStorageFs();
    final first = await SettingsStore.open(fs, _path);
    expect(first.value.editablePictures, isFalse);
    await first.update((s) => s.copyWith(editablePictures: true));
    final second = await SettingsStore.open(fs, _path);
    expect(second.value.editablePictures, isTrue);
    await second.update((s) => s.copyWith(welcomeSeen: true));
    expect(
      (await SettingsStore.open(fs, _path)).value.editablePictures,
      isTrue,
    );
    expect(AppSettings.fromJson({'theme': 'dark'}).editablePictures, isFalse);
  });
}
