import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  Future<(EditorController, NodeId)> pump(
    WidgetTester tester, {
    Size size = const Size(1000, 800),
    Locale locale = const Locale('en'),
  }) async {
    setSurface(tester, size);
    final c = makeController(profile: BoardProfile.diagram);
    await tester.pumpWidget(
      host(
        BoardNoticeHost(
          child: BoardWorkspace(
            controller: c,
            initialDensity: BoardDensity.touch,
            canvas: const FakeCanvas(),
          ),
        ),
        locale: locale,
      ),
    );
    c.run('tool.select');
    final zone = c.insertShape(
      'net.zone',
      center: const Vec2(200, 400),
      w: 300,
      h: 200,
    );
    for (final x in [140.0, 260.0]) {
      c.insertShape('basic.rect', center: Vec2(x, 400), w: 60, h: 40);
    }
    expect(c.document.childrenOf(zone), hasLength(2));
    c.select([zone]);
    await tester.pump();
    return (c, zone);
  }

  final trash = find.byKey(const ValueKey('cmd:edit.delete'));

  for (final (locale, size, words, undo) in [
    (const Locale('en'), const Size(1000, 800), '3 elements deleted', 'Undo'),
    (
      const Locale('es'),
      const Size(390, 844),
      '3 elementos eliminados',
      'Deshacer',
    ),
  ]) {
    testWidgets('from the bar, in ${locale.languageCode} at ${size.width}', (
      tester,
    ) async {
      final (c, zone) = await pump(tester, size: size, locale: locale);
      await tester.tap(trash.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(c.document.contains(zone), isFalse);
      expect(find.text(words), findsOneWidget);

      await tester.tap(find.text(undo));
      await tester.pumpAndSettle();
      expect(c.document.childrenOf(zone), hasLength(2));
      expect(find.text(words), findsNothing);
    });
  }

  testWidgets('Undo leaves alone what was drawn after it', (tester) async {
    final (c, zone) = await pump(tester);
    c.run('edit.delete');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    final later = c.insertShape('basic.rect', center: const Vec2(700, 300));
    await tester.pump();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(c.document.contains(later), isTrue);
    expect(c.document.contains(zone), isFalse);
  });

  testWidgets('a zone with nothing in it, and a box, say nothing', (
    tester,
  ) async {
    final (c, zone) = await pump(tester);
    c.select([c.document.childrenOf(zone).first.id]);
    c.run('edit.delete');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('notice')), findsNothing);
  });
}
