import 'dart:async';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/platform/store_review.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/shell/store_rating.dart';
import 'package:board_app/storage/settings_store.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

final class _FakeReview implements StoreReview {
  int asked = 0;

  @override
  Future<void> ask() async => asked++;
}

void main() {
  late ManualClock clock;
  late _FakeReview review;
  late AppServices services;

  Future<ShellController> open(WidgetTester tester) async {
    clock = ManualClock();
    review = _FakeReview();
    services = await memoryServices(clock: clock, review: review);
    return pumpApp(tester, services);
  }

  void draw(ShellController shell) =>
      shell.newDocument(profile: BoardProfile.diagram).controller
        ..insertShape('basic.rect', center: const Vec2(200, 150))
        ..setTool('select');

  void exported(ShellController shell) =>
      shell.notify(const ExportedNotice(FileKind.pdf));

  Future<void> quiet(WidgetTester tester) async {
    await frames(tester);
    clock.advance(ratingPause);
    await frames(tester);
  }

  testWidgets('an export and two quiet seconds', (tester) async {
    final shell = await open(tester);
    draw(shell);
    await frames(tester);
    await quiet(tester);
    expect(review.asked, 0, reason: 'nothing went well yet');
    exported(shell);
    await frames(tester);
    expect(review.asked, 0);
    await quiet(tester);
    expect(review.asked, 1);
    expect(services.settings.value.ratingAskedAt, clock.now());
  });

  testWidgets('a busy person is asked when they come home', (tester) async {
    final shell = await open(tester);
    draw(shell);
    await frames(tester);
    exported(shell);
    await frames(tester);
    await tester.tapAt(const Offset(700, 500));
    await quiet(tester);
    expect(review.asked, 0);
    exported(shell);
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await quiet(tester);
    expect(review.asked, 0);
    shell.activate(null);
    await quiet(tester);
    expect(review.asked, 1);
  });

  testWidgets('never with a pen, presenting or under a sheet', (tester) async {
    final shell = await open(tester);
    draw(shell);
    final c = shell.active!.controller;
    for (final tool in ['pen', 'eraser']) {
      c.setTool(tool);
      exported(shell);
      await quiet(tester);
      expect(review.asked, 0, reason: tool);
    }
    c.setTool('select');
    shell.present(shell.active!);
    exported(shell);
    await quiet(tester);
    expect(review.asked, 0, reason: 'presenting');
    shell.stopPresenting();
    await frames(tester);
    final context = tester.element(find.byType(Scaffold).first);
    unawaited(
      showDialog<void>(context: context, builder: (_) => const SizedBox()),
    );
    exported(shell);
    await quiet(tester);
    expect(review.asked, 0, reason: 'a dialog is open');
    Navigator.of(context, rootNavigator: true).pop();
    await frames(tester, 12);
    exported(shell);
    await quiet(tester);
    expect(review.asked, 1);
  });

  testWidgets('home from the third document, not from the second', (
    tester,
  ) async {
    final shell = await open(tester);
    for (var i = 1; i <= ratingDocuments; i++) {
      draw(shell);
      await shell.flushAll();
      shell.activate(null);
      await quiet(tester);
      expect(review.asked, i < ratingDocuments ? 0 : 1, reason: '$i');
    }
    await services.settings.update(
      (s) => AppSettings.fromJson(s.toJson()..remove('ratingAskedAt')),
    );
    final id = services.library.documents.first.id;
    await shell.flushAll();
    for (final s in [...shell.sessions]) {
      await shell.close(s);
    }
    await shell.openLibraryDocument(id);
    await frames(tester);
    shell.activate(null);
    await quiet(tester);
    expect(review.asked, 1);
  });

  testWidgets('three times a year at most', (tester) async {
    final shell = await open(tester);
    draw(shell);
    await frames(tester);
    for (var day = 0; day < 365; day++) {
      exported(shell);
      await quiet(tester);
      clock.advance(const Duration(days: 1));
    }
    expect(review.asked, 3);
  });

  test('the last time is remembered, and settings without it are read', () {
    final at = DateTime.fromMillisecondsSinceEpoch(1766577600000);
    final kept = AppSettings.fromJson(
      const AppSettings().copyWith(ratingAskedAt: at).toJson(),
    );
    expect(kept.ratingAskedAt, at);
    expect(const AppSettings().toJson().containsKey('ratingAskedAt'), isFalse);
    expect(AppSettings.fromJson(const {}).ratingAskedAt, isNull);
  });
}
