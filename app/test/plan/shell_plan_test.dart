import 'package:board_app/app/app_services.dart';
import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/session_env.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/templates/templates.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../pdf/fake_pdf_engine.dart';
import '../pdf/import_command_test.dart' show PdfTestDialogs;
import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);

  late PlanStore plan;
  late FakeDialogs dialogs;
  late PdfTestDialogs pdfDialogs;
  late ShellController shell;
  late List<PlusFeature> offered;

  late bool accepts;

  DocumentTemplate template(String id) =>
      documentTemplates.firstWhere((t) => t.id == id);

  setUp(() async {
    plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
    dialogs = FakeDialogs();
    pdfDialogs = PdfTestDialogs(dialogs);
    final base = await memoryServices(dialogs: dialogs);
    shell = ShellController(
      AppServices(
        env: SessionEnv(
          clock: base.env.clock,
          clipboard: base.env.clipboard,
          normalizer: base.env.normalizer,
          renderer: base.env.renderer,
          shapes: base.env.shapes,
          measurer: base.env.measurer,
          shortcuts: base.env.shortcuts,
          pdfEngine: FakePdfEngine([
            (width: 595.28, height: 841.89, quarterTurns: 0),
          ]),
        ),
        fs: base.fs,
        library: base.library,
        settings: base.settings,
        dialogs: pdfDialogs,
        packs: base.packs,
        plan: plan,
      ),
    );
    offered = [];
    accepts = false;
    shell.offerPlus = (feature) async {
      offered.add(feature);
      if (accepts) await plan.buy((await plan.offers()).first);
      return plan.isPlus;
    };
  });
  tearDown(() => shell.dispose());

  test('blank documents of every kind never ask, however many', () async {
    for (var i = 0; i < 3; i++) {
      for (final profile in BoardProfile.values) {
        final s = await shell.createDocument(profile: profile);
        expect(s, isNotNull, reason: profile.id);
        expect(s!.document.root.profile, profile);
        await shell.save(s..controller.insertShape('basic.rect'));
      }
    }
    expect(shell.quickPage(), isNotNull);
    expect(await shell.createDocument(), isNotNull);
    expect(offered, isEmpty);
    expect(shell.services.library.documents, hasLength(12));
  });

  test('a blank document exists as soon as it is asked for', () {
    shell.createDocument(profile: BoardProfile.board);
    expect(shell.sessions, hasLength(1));
  });

  test('importing a PDF never asks', () async {
    for (var i = 0; i < 4; i++) {
      final s = await shell.importPdfFile(
        PickedFile(name: 'Lecture $i.pdf', bytes: fakePdfBytes),
      );
      expect(s, isNotNull);
    }
    expect(offered, isEmpty);
  });

  test('every export never asks', () async {
    final s = (await shell.createDocument(profile: BoardProfile.board))!;
    for (final kind in [FileKind.png, FileKind.svg, FileKind.pdf]) {
      await shell.export(s, kind);
    }
    expect(dialogs.exports.map((e) => e.$3), [
      FileKind.png,
      FileKind.svg,
      FileKind.pdf,
    ]);
    expect(offered, isEmpty);
  });

  test('duplicating a document never asks', () async {
    for (var i = 0; i < 4; i++) {
      final s = (await shell.createDocument(profile: BoardProfile.board))!;
      await shell.save(s..controller.insertShape('basic.rect'));
    }
    final id = shell.services.library.documents.first.id;
    await shell.duplicateEntry(id);
    expect(shell.services.library.documents, hasLength(5));
    expect(offered, isEmpty);
  });

  test('a template stops at the offer; declining makes nothing', () async {
    expect(await shell.createDocument(template: template('kanban')), isNull);
    expect(offered, [PlusFeature.documentTemplates]);
    expect(shell.sessions, isEmpty);
  });

  test('buying at the offer makes the template that was asked for', () async {
    accepts = true;
    final s = await shell.createDocument(template: template('classDiagram'));
    expect(s, isNotNull);
    expect(s!.document.root.profile, BoardProfile.diagram);
    final blank = shell.newDocument(profile: BoardProfile.diagram);
    expect(
      s.document.toNodeList().length,
      greaterThan(blank.document.toNodeList().length),
    );
    expect(
      await shell.createDocument(template: template('network')),
      isNotNull,
    );
    expect(offered, [PlusFeature.documentTemplates]);
  });

  test(
    'a document made from a template stays editable on the free plan',
    () async {
      accepts = true;
      final s = (await shell.createDocument(template: template('kanban')))!;
      expect(await shell.save(s), isTrue);
      await plan.debugReset();
      expect(plan.isPlus, isFalse);
      s.controller.insertShape('basic.rect');
      expect(await shell.save(s), isTrue);
      expect(offered, [PlusFeature.documentTemplates]);
    },
  );

  test('with nobody to show the offer, a template is just refused', () async {
    shell.offerPlus = null;
    expect(await shell.createDocument(template: template('kanban')), isNull);
    expect(await shell.createDocument(profile: BoardProfile.board), isNotNull);
  });

  test('a build that cannot sell never offers', () async {
    final free = ShellController(await memoryServices());
    addTearDown(free.dispose);
    free.offerPlus = (feature) async {
      offered.add(feature);
      return false;
    };
    for (final t in documentTemplates) {
      expect(await free.createDocument(template: t), isNotNull, reason: t.id);
    }
    expect(offered, isEmpty);
  });
}
