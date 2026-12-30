import 'dart:typed_data';

import 'package:board_app/app/boards_app.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/recognition/text_recognizer.dart';
import 'package:board_app/search/handwriting_reader.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/app_harness.dart' show frames;
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/handwriting.dart';
import '../support/preview.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  const sizes = {
    'phone320': Size(320, 640),
    'phone390': Size(390, 844),
    'tablet': Size(820, 1180),
    'desktop': Size(1280, 800),
  };
  const notes = [
    'Apuntes de termodinámica',
    'La energía interna depende de la temperatura',
    'El calor pasa del cuerpo caliente al frío',
    'Examen parcial el viernes en el laboratorio',
  ];
  for (final (MapEntry(key: name, value: size), language, dark) in [
    for (final e in sizes.entries) ...[(e, 'en', false), (e, 'es', true)],
  ]) {
    testWidgets(
      'what is written by hand is found from the home screen: $name $language',
      variant: TargetPlatformVariant.only(
        name == 'desktop' ? TargetPlatform.macOS : TargetPlatform.iOS,
      ),
      (tester) async {
        setPreviewWindow(tester, size, phone: size.width < 700);
        final clock = ManualClock(DateTime.utc(2026, 12, 8, 9));
        final eye = FakeTextRecognizer();
        final services = await memoryServices(
          clock: clock,
          recognizer: eye,
          inkPicture: (_, _, _) async => Uint8List(1),
          cloud: FakeCloud().account(),
          plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
        );
        await services.settings.update(
          (s) => s.copyWith(
            languageCode: (value: language),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          ),
        );
        await tester.runAsync(loadAppFonts);
        await initializeDateFormatting();
        services.handwriting!.start();
        addTearDown(services.handwriting!.dispose);
        final shell = ShellController(services);
        addTearDown(shell.dispose);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: BoardsApp(services: services, shell: shell),
          ),
        );

        Future<void> pass([int seconds = 3]) async {
          for (var i = 0; i < seconds * 4; i++) {
            clock.advance(const Duration(milliseconds: 250));
            await frames(tester, 3);
          }
        }

        Future<void> shoot(String what) async {
          if (previewDir == null) return;
          await writeShot(
            tester,
            boundary,
            'handwriting_${what}_${name}_${dark ? 'dark' : 'light'}_$language',
          );
        }

        final session = shell.newDocument(profile: BoardProfile.notebook)
          ..rename(language == 'es' ? 'Física 2' : 'Physics 2');
        await pass(1);
        final c = session.controller;
        final paper = (c.document.node(c.pageId)! as PageNode).paperRect!;
        final hand = Handwriting(seed: 2);
        final unit =
            (paper.width - 80) / Handwriting.widthOf(notes[1], 1) * .95;
        final written = [
          for (final (i, text) in notes.indexed)
            hand
                .line(
                  text,
                  x: 40,
                  baseline: paper.height * .2 + i * 44 * unit,
                  unit: unit,
                )
                .strokes,
        ];
        addInk(c, [for (final l in written) ...l], size: 2);

        Rect2 boxOf(Iterable<HandStroke> strokes) =>
            Rect2.fromPoints([for (final s in strokes) ...s.points]);
        final boxes = [
          for (final l in written)
            for (final s in l) boxOf([s]),
        ];
        final area = HandwritingReader.areasOf(
          boxes,
          HandwritingReader.scaleFor(boxes),
        ).single.whole;
        eye.lines = [
          for (final (i, l) in written.indexed)
            if (boxOf(l) case final b)
              RecognizedLine(
                text: notes[i],
                left: (b.left - area.left) / area.width,
                top: (b.top - area.top) / area.height,
                width: b.width / area.width,
                height: b.height / area.height,
              ),
        ];
        await pass(1);
        shell.activate(null);
        await pass(1);
        final id = services.library.documents.single.id;

        services.env.handwriting!.touched();
        await tester.enterText(_key('home:search'), 'temperatura');
        FocusManager.instance.primaryFocus?.unfocus();
        await frames(tester, 3);
        clock.advance(const Duration(milliseconds: 300));
        await frames(tester, 20);
        expect(_key('inside:reading'), findsOneWidget);
        await shoot('home_reading');
        await pass(4);
        expect(_key('inside:reading'), findsNothing);
        expect(_key('inside:$id'), findsOneWidget);
        await shoot('home_found');

        await tester.enterText(_key('home:search'), 'xyz');
        FocusManager.instance.primaryFocus?.unfocus();
        await pass();
        expect(_key('inside:handwriting'), findsOneWidget);
        await shoot('home_none');

        await tester.enterText(_key('home:search'), 'temperatura');
        FocusManager.instance.primaryFocus?.unfocus();
        await pass();
        await tester.tap(_key('inside:$id'));
        await pass();
        final search = shell.active!.find;
        expect(search.hits.single.isInk, isTrue);
        expect(search.isReading, isFalse);
        await shoot('opened');

        search.typed = 'xyz';
        await pass();
        expect(_key('find:handwriting'), findsOneWidget);
        await shoot('none');
        expect(tester.takeException(), isNull);
      },
    );
  }
}
