import 'dart:ui' show Locale;

import 'package:board_app/app/app_services.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/session_env.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart' show ImportWarning;
import 'package:board_shapes/board_shapes.dart' show CoverDesigns;
import 'package:board_ui/board_ui.dart' show NotebookSetup;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../pdf/fake_pdf_engine.dart';
import '../pdf/import_command_test.dart' show PdfTestDialogs;
import '../support/fakes.dart';
import 'shell_controller_test.dart' show FakePrompts;

final class NotebookFakePrompts implements ShellPrompts, NotebookPrompts {
  final FakePrompts _inner = FakePrompts();

  NotebookSetup? Function(NotebookSetup initial)? answer;

  NotebookSetup? asked;

  Locale locale = const Locale('en');

  @override
  AppL10n get strings => lookupAppL10n(locale);

  @override
  Future<NotebookSetup?> askNotebookSetup(NotebookSetup initial) async {
    asked = initial;
    return answer?.call(initial);
  }

  @override
  Future<String?> askTitle(String current) => _inner.askTitle(current);

  @override
  Future<bool> confirmImport(String fileName) => _inner.confirmImport(fileName);

  @override
  Future<bool> confirmDeleteForever(String title) =>
      _inner.confirmDeleteForever(title);

  @override
  Future<void> showImportWarnings(List<ImportWarning> warnings) =>
      _inner.showImportWarnings(warnings);

  @override
  Future<void> showImportSummary(ImportSummary summary) =>
      _inner.showImportSummary(summary);

  @override
  Future<void> showSettings() => _inner.showSettings();

  @override
  void showAbout() => _inner.showAbout();

  @override
  bool insertAtCaret(String text) => _inner.insertAtCaret(text);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);

  late ManualClock clock;
  late PdfTestDialogs dialogs;
  late NotebookFakePrompts prompts;
  late ShellController shell;

  setUp(() async {
    clock = ManualClock(DateTime.utc(2026, 12, 8, 9));
    final inner = FakeDialogs();
    final base = await memoryServices(clock: clock, dialogs: inner);
    dialogs = PdfTestDialogs(inner);
    prompts = NotebookFakePrompts();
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
        dialogs: dialogs,
        packs: base.packs,
      ),
    )..prompts = prompts;
  });
  tearDown(() => shell.dispose());

  LibraryStore library() => shell.services.library;

  test('a quick page is a dated notebook that asks nothing', () async {
    final s = shell.quickPage();
    expect(shell.active, s);
    expect(s.document.root.profile, BoardProfile.notebook);
    expect(s.document.root.title, 'Dec 8, 2026');
    expect(s.document.root.cover, isNull);
    expect(s.document.pages.single.paperSize, isNotNull);
    expect(prompts.asked, isNull);
    expect(library().documents, isEmpty);
  });

  test(
    'quick pages of one day are numbered; the trash does not count',
    () async {
      Future<String?> write() async {
        final s = shell.quickPage();
        s.controller.insertShape('basic.rect');
        expect(await shell.save(s), isTrue);
        return s.document.root.title;
      }

      expect(await write(), 'Dec 8, 2026');
      expect(await write(), 'Dec 8, 2026 (2)');
      expect(await write(), 'Dec 8, 2026 (3)');
      final first = library().documents.singleWhere(
        (e) => e.title == 'Dec 8, 2026',
      );
      await library().moveToTrash(first.id);
      expect(shell.quickPage().document.root.title, 'Dec 8, 2026');
    },
  );

  test('the dated title speaks the person\'s language', () async {
    prompts.locale = const Locale('es');
    expect(shell.datedTitle, '8 dic 2026');
    expect(shell.quickPage().document.root.title, '8 dic 2026');
  });

  test('New notebook asks, then makes and saves what was chosen', () async {
    prompts.answer = (initial) => initial.copyWith(
      title: 'Calculus',
      cover: 'mountains',
      coverColor: CoverDesigns.palette[2],
    );
    final s = await shell.newNotebook();
    expect(s, isNotNull);
    expect(prompts.asked!.title, 'Dec 8, 2026');
    expect(s!.document.root.title, 'Calculus');
    expect(s.document.root.cover, 'mountains');
    expect(s.document.root.coverColor, CoverDesigns.palette[2]);
    final e = library().documents.single;
    expect(e.title, 'Calculus');
    expect(e.profile, BoardProfile.notebook);
    expect(e.cover, 'mountains');
    expect(e.coverColor, CoverDesigns.palette[2]);
  });

  test('a notebook nobody named takes the date', () async {
    prompts.answer = (initial) => initial.copyWith(title: '  ');
    final s = await shell.newNotebook();
    expect(s!.document.root.title, 'Dec 8, 2026');
  });

  test('a cancelled sheet makes nothing', () async {
    prompts.answer = (_) => null;
    expect(await shell.newNotebook(), isNull);
    expect(shell.sessions, isEmpty);
    expect(library().documents, isEmpty);
  });

  test('prompts that cannot ask make nothing', () async {
    shell.prompts = FakePrompts();
    expect(await shell.newNotebook(), isNull);
    expect(shell.sessions, isEmpty);
  });

  test(
    'the sheet starts from the subject shown: its name and colour',
    () async {
      final s = await library().createSubject(
        'History',
        color: CoverDesigns.palette[4],
      );
      shell.homeSubject.value = s.id;
      final setup = shell.newNotebookSetup();
      expect(setup.title, 'History');
      expect(setup.coverColor, CoverDesigns.palette[4]);
    },
  );

  group('new documents go into the subject the home shows', () {
    late LibrarySubject maths;

    setUp(() async {
      maths = await library().createSubject('Maths');
      shell.homeSubject.value = maths.id;
    });

    test('a new notebook', () async {
      prompts.answer = (initial) => initial;
      await shell.newNotebook();
      expect(library().documents.single.subject, maths.id);
    });

    test('a quick page, once written on', () async {
      final s = shell.quickPage();
      s.controller.insertShape('basic.rect');
      expect(await shell.save(s), isTrue);
      expect(library().documents.single.subject, maths.id);
    });

    test('an imported PDF', () async {
      dialogs.pdf = PickedFile(name: 'Lecture.pdf', bytes: fakePdfBytes);
      expect(await shell.importPdf(), isNotNull);
      expect(library().documents.single.subject, maths.id);
    });

    test('a profile card, but none when the home shows "All"', () async {
      shell.homeSubject.value = null;
      final s = shell.newDocument(profile: BoardProfile.diagram);
      s.controller.insertShape('basic.rect');
      await shell.save(s);
      expect(library().documents.single.subject, isNull);
    });

    test('a document moved later stays where it was moved', () async {
      prompts.answer = (initial) => initial;
      final s = await shell.newNotebook();
      final id = library().documents.single.id;
      await library().setEntrySubject(id, null);
      s!.controller.insertShape('basic.rect');
      await shell.save(s);
      expect(library().entry(id)!.subject, isNull);
    });
  });
}
