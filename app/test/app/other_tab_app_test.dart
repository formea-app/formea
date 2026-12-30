import 'dart:async';

import 'package:board_app/app/other_tab_app.dart';
import 'package:board_app/platform/tab_guard.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Guard implements TabGuard {
  int asked = 0;
  final Completer<void> got = Completer<void>();

  @override
  Future<bool> claim() async => false;

  @override
  Future<void> get granted => got.future;

  @override
  void askForIt() => asked++;

  @override
  bool get lost => false;

  @override
  set beforeYield(Future<void> Function()? save) {}
}

void main() {
  testWidgets('says why and asks the other tab for the app once', (t) async {
    final guard = _Guard();
    await t.pumpWidget(OtherTabApp(guard: guard));
    await t.pumpAndSettle();
    expect(find.text('Formea is open in another tab'), findsOneWidget);
    expect(guard.asked, 0);
    await t.tap(find.byKey(const ValueKey('tab:useHere')));
    await t.pump();
    expect(guard.asked, 1);
    await t.tap(find.byKey(const ValueKey('tab:useHere')), warnIfMissed: false);
    await t.pump();
    expect(guard.asked, 1);
    expect(t.takeException(), isNull);
  });

  testWidgets('back from paying, it asks for the app on its own', (t) async {
    final guard = _Guard();
    await t.pumpWidget(OtherTabApp(guard: guard, takeOver: true));
    await t.pump();
    expect(guard.asked, 1);
    await t.tap(find.byKey(const ValueKey('tab:useHere')), warnIfMissed: false);
    await t.pump();
    expect(guard.asked, 1);
    expect(t.takeException(), isNull);
  });

  testWidgets('fits a phone in Spanish', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    await t.pumpWidget(OtherTabApp(guard: _Guard()));
    await t.pumpAndSettle();
    expect(find.text('Formea está abierta en otra pestaña'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
