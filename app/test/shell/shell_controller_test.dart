import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/packs/pack_compile.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_app/templates/templates.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    show
        EditorController,
        EraserChoice,
        EraserSize,
        NotebookEditing,
        StripInsets,
        terminalsOf;
import 'package:board_io/board_io.dart';
import 'package:flutter/widgets.dart' hide RichText;
import 'package:flutter_test/flutter_test.dart';

import '../packs/pack_store_test.dart' show awsZip;
import '../support/drawio_files.dart';
import '../support/fakes.dart';

const String drawio =
    '<mxfile><diagram name="Page-1"><mxGraphModel><root>'
    '<mxCell id="0"/><mxCell id="1" parent="0"/>'
    '<mxCell id="2" value="Hello" style="rounded=0;" vertex="1" parent="1">'
    '<mxGeometry x="10" y="10" width="120" height="60" as="geometry"/>'
    '</mxCell></root></mxGraphModel></diagram></mxfile>';

final Uint8List _plainPng = Uint8List.fromList([
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0,
  0,
  0,
  13,
  0x49,
  0x48,
  0x44,
  0x52,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  1,
  8,
  6,
  0,
  0,
  0,
  0x1F,
  0x15,
  0xC4,
  0x89,
]);

final class FakePrompts implements ShellPrompts {
  String? title;
  bool importAnswer = true;
  List<ImportWarning>? warnings;

  @override
  AppL10n get strings => lookupAppL10n(const Locale('en'));

  @override
  Future<String?> askTitle(String current) async => title;

  @override
  Future<bool> confirmImport(String fileName) async => importAnswer;

  bool deleteAnswer = true;
  final List<String> deleteAsked = [];

  @override
  Future<bool> confirmDeleteForever(String title) async {
    deleteAsked.add(title);
    return deleteAnswer;
  }

  @override
  Future<void> showImportWarnings(List<ImportWarning> warnings) async =>
      this.warnings = warnings;

  final List<ImportSummary> summaries = [];

  @override
  Future<void> showImportSummary(ImportSummary summary) async =>
      summaries.add(summary);

  @override
  Future<void> showSettings() async {}

  @override
  void showAbout() {}

  @override
  bool insertAtCaret(String text) => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeDialogs dialogs;
  late MemoryStorageFs fs;
  late ShellController shell;
  late List<ShellNotice> notices;

  setUp(() async {
    dialogs = FakeDialogs();
    fs = MemoryStorageFs();
    shell = ShellController(await memoryServices(dialogs: dialogs, fs: fs))
      ..prompts = FakePrompts();
    notices = [];
    shell.notices.listen(notices.add);
  });
  tearDown(() => shell.dispose());

  test('a new document opens at once and is not kept untouched', () async {
    final s = shell.newDocument(profile: BoardProfile.sketch);
    expect(shell.active, s);
    expect(s.document.root.profile, BoardProfile.sketch);
    expect(await shell.close(s), isTrue);
    expect(shell.active, isNull);
    expect(shell.services.library.documents, isEmpty);
  });

  test('a new notebook opens on its first sheet at the reading zoom', () {
    final s = shell.newDocument(profile: BoardProfile.notebook);
    final c = s.controller..viewportSize = const Vec2(390, 844);
    final sheet = s.document.pages.single;
    expect(sheet.paperSize, isNotNull);
    expect(sheet.paper, 'ruled.wide');
    expect(c.pageId, sheet.id);
    expect(c.camera.zoom, closeTo((390 - 32) / sheet.paperSize!.x, 1e-9));
    final top = c.camera.toScreen(Vec2.zero);
    expect(top.x, closeTo(16, 1e-9));
    expect(top.y, greaterThan(16));
  });

  test('a template builds into a new document, which is kept once '
      'changed', () async {
    final tpl = documentTemplates.firstWhere((t) => t.id == 'flowchart');
    final s = shell.newDocument(template: tpl);
    expect(s.document.root.profile, BoardProfile.diagram);
    expect(documentJson(s.document), contains('Start'));
    expect(s.controller.canUndo, isFalse);
    s.rename('Release flow');
    expect(await shell.close(s), isTrue);
    expect(shell.services.library.documents.single.title, 'Release flow');
  });

  test('the messages of the sequence template are attached to its lifelines '
      'and level', () {
    final tpl = documentTemplates.firstWhere((t) => t.id == 'sequence');
    final c = shell.newDocument(template: tpl).controller;
    final messages = c.document.allNodes.whereType<ConnectorNode>().toList();
    expect(messages, hasLength(4));
    void expectLevel() {
      for (final m in messages) {
        final a = c.scene.endpointPosition(m.id, start: true);
        final b = c.scene.endpointPosition(m.id, start: false);
        expect(a.y, closeTo(b.y, 1e-3));
        expect((a.x - b.x).abs(), greaterThan(150));
      }
    }

    expectLevel();
    c
      ..select([c.document.allNodes.whereType<ShapeNode>().elementAt(1).id])
      ..moveSelectionBy(const Vec2(40, 12));
    expectLevel();
  });

  test('the circuit template opens whole on a wide and low window, until '
      'the person moves the view', () {
    final tpl = documentTemplates.firstWhere((t) => t.id == 'circuit');
    final c = shell.newDocument(template: tpl).controller;
    void expectWhole(StripInsets chrome) {
      for (final w in c.document.allNodes.whereType<ShapeNode>()) {
        final b = c.scene.boundsOf(w.id);
        expect(c.camera.toScreen(b.topLeft).y, greaterThan(chrome.top));
        expect(
          c.camera.toScreen(b.bottomRight).y,
          lessThan(c.viewportSize.y - chrome.bottom),
        );
      }
    }

    c.viewportSize = const Vec2(1280, 760);
    expectWhole(StripInsets.zero);
    const chrome = StripInsets(top: 110, bottom: 60);
    c.stripInsets = chrome;
    expectWhole(chrome);
    c.zoomTo(1.5);
    c.stripInsets = StripInsets.zero;
    expect(c.camera.zoom, 1.5);
  });

  test('the circuit template is wired at the terminals of its symbols, and '
      'its readings follow from its parts', () {
    final tpl = documentTemplates.firstWhere((t) => t.id == 'circuit');
    final c = shell.newDocument(template: tpl).controller;
    final wires = c.document.allNodes.whereType<ConnectorNode>().toList();
    expect(wires, hasLength(7));
    expect(c.profile.id, BoardProfile.notebook);
    expect(c.toolId, 'pen');
    expect(c.canUndo, isFalse);
    final sheet = c.document.node(c.pageId)! as PageNode;
    expect(sheet.paper, 'grid.small');
    final size = sheet.paperSize!;
    for (final n in c.document.allNodes) {
      if (n is! ShapeNode && n is! ConnectorNode) continue;
      final b = c.scene.boundsOf(n.id);
      expect(b.left, greaterThan(20));
      expect(b.top, greaterThan(70));
      expect(b.right, lessThan(size.x - 20));
      expect(b.bottom, lessThan(size.y * 0.6));
    }
    for (final w in wires) {
      for (final end in [w.from, w.to]) {
        final bound = end as BoundEndpoint;
        final at = bound.anchor as FixedAnchor;
        final part = c.document.node(bound.node)! as ShapeNode;
        expect(
          [
            for (final p in terminalsOf(c, part))
              (p.u - at.u).abs() + (p.v - at.v).abs(),
          ].reduce(math.min),
          closeTo(0, 1e-3),
          reason: '${part.id}',
        );
      }
    }
    expect(c.scene.wireJoints(c.pageId), isNotEmpty);
    final text = documentJson(c.document);
    for (final value in ['9 V', 'R1 = 1 kΩ', 'R2 = 2 kΩ', '3 mA', '6 V']) {
      expect(text, contains(value));
    }
  });

  test('the pen left blue in a notebook is blue in every document, open or '
      'new, and after a restart', () async {
    const blue = ColorValue(0xFF2F6FED);
    ColorValue pen(EditorController c) {
      c.run('tool.pen');
      return ColorValue.fromJson(c.toolArgs['color'])!;
    }

    final notebook = shell.newDocument(profile: BoardProfile.notebook);
    final board = shell.newDocument(profile: BoardProfile.board);
    expect(pen(board.controller), isNot(blue));
    notebook.controller.setTool('pen', args: {'color': blue.toHex()});
    expect(pen(board.controller), blue);
    final later = shell.newDocument(profile: BoardProfile.sketch);
    expect(pen(later.controller), blue);

    await Future<void>.delayed(Duration.zero);
    final again = ShellController(await memoryServices(fs: fs));
    addTearDown(again.dispose);
    final next = again.newDocument(profile: BoardProfile.notebook);
    expect(pen(next.controller), blue);
  });

  test('the eraser chosen in one document is the one of every document', () {
    final notebook = shell.newDocument(profile: BoardProfile.notebook);
    final board = shell.newDocument(profile: BoardProfile.board);
    const mine = EraserChoice(size: EraserSize.large, highlighterOnly: true);
    notebook.controller.updateSettings((s) => s.copyWith(eraser: mine));
    expect(board.controller.settings.eraser, mine);
    expect(shell.newDocument().controller.settings.eraser, mine);
  });

  test('draw and hold turned off is off in every document', () async {
    final open = shell.newDocument(profile: BoardProfile.notebook);
    expect(open.controller.settings.drawAndHold, isTrue);
    await shell.services.settings.update((s) => s.copyWith(drawAndHold: false));
    expect(open.controller.settings.drawAndHold, isFalse);
    expect(shell.newDocument().controller.settings.drawAndHold, isFalse);
  });

  test('imports a draw.io file into the library', () async {
    dialogs.drawio = PickedFile(
      name: 'network.drawio',
      bytes: Uint8List.fromList(utf8.encode(drawio)),
    );
    final s = await shell.importDrawio();
    expect(s, isNotNull);
    expect(s!.title, 'network');
    expect(documentJson(s.document), contains('Hello'));
    expect(shell.services.library.documents.single.title, 'network');
  });

  test('a draw.io file chosen with Open is offered for import', () async {
    dialogs.document = PickedFile(
      name: 'flow.xml',
      bytes: Uint8List.fromList(utf8.encode(drawio)),
      path: '/files/flow.xml',
    );
    final s = await shell.openFile();
    expect(s, isNotNull);
    expect(shell.services.library.documents, hasLength(1));
  });

  for (final ext in ['svg', 'png']) {
    test('a .drawio.$ext opens as the diagram it carries', () async {
      dialogs.document = drawioFile(
        'wrapped.drawio.$ext',
        as: 'Network.drawio.$ext',
      );
      final opened = (await shell.openFile())!;
      expect(opened.title, 'Network', reason: 'both extensions go');
      expect(opened.document.allNodes.whereType<ShapeNode>(), isNotEmpty);

      dialogs.drawio = dialogs.document;
      final imported = (await shell.importDrawio())!;
      expect(
        imported.document.allNodes.whereType<ShapeNode>().map(
          (n) => n.text.plainText,
        ),
        opened.document.allNodes.whereType<ShapeNode>().map(
          (n) => n.text.plainText,
        ),
      );
      expect(notices, isEmpty);
    });
  }

  group('an exported picture opens again', () {
    DocumentSession drawn() {
      final s = shell.newDocument(profile: BoardProfile.diagram);
      final c = s.controller..run('page.add');
      final second = c.pageId;
      c
        ..insertShape('basic.ellipse', props: _words('Second page'))
        ..pageId = s.document.pages.first.id
        ..insertShape('basic.rect', props: _words('Server'));
      expect(c.pageId, isNot(second));
      return s;
    }

    for (final kind in [FileKind.png, FileKind.svg]) {
      test('as a new document, from ${kind.name}', () async {
        final s = drawn();
        await shell.services.settings.update(
          (s) => s.copyWith(editablePictures: true),
        );
        await shell.export(s, kind);
        final (_, bytes, _) = dialogs.exports.single;

        dialogs.document = PickedFile(
          name: 'Network.${kind.name}',
          bytes: bytes,
          path: '/files/Network.${kind.name}',
        );
        final again = (await shell.openFile())!;
        expect(again, isNot(same(s)));
        expect(again.title, 'Network');
        expect(
          again.document.allNodes.whereType<ShapeNode>().single,
          s.document.allNodes.whereType<ShapeNode>().singleWhere(
            (n) => n.shape == 'basic.rect',
          ),
        );
        expect(again.isDirty, isFalse);
        expect(shell.services.library.documents.single.title, 'Network');
        expect(fs.paths, isNot(contains('/files/Network.${kind.name}')));
        expect(notices.whereType<OpenFailedNotice>(), isEmpty);
      });

      test('not unless the person asked for it, from ${kind.name}', () async {
        final s = drawn();
        await shell.export(s, kind);
        final (_, bytes, _) = dialogs.exports.single;
        expect(documentInPicture(bytes), isNull);
        dialogs.document = PickedFile(name: 'a.${kind.name}', bytes: bytes);
        expect(await shell.openFile(), isNull);
      });
    }

    test('one damaged on the way is told', () async {
      dialogs.document = PickedFile(
        name: 'a.png',
        bytes: pngWithDocument(tinyPng, Uint8List.fromList([80, 75, 3, 4])),
      );
      expect(await shell.openFile(), isNull);
      await pumpEventQueue();
      expect(notices.whereType<OpenFailedNotice>(), hasLength(1));
    });
  });

  test('a picture without a diagram inside says that, not a crash', () async {
    dialogs.document = PickedFile(name: 'photo.png', bytes: _plainPng);
    expect(await shell.openFile(), isNull);
    dialogs.drawio = PickedFile(
      name: 'logo.svg',
      bytes: utf8.encode('<svg xmlns="http://www.w3.org/2000/svg"/>'),
    );
    expect(await shell.importDrawio(), isNull);
    await pumpEventQueue();
    final l = lookupAppL10n(const Locale('en'));
    expect(
      [for (final n in notices) describeNotice(l, n)],
      [
        '“photo.png” is only a picture: it was saved without its '
            'document inside.',
        '“logo.svg” is only a picture: it was saved without its '
            'document inside.',
      ],
    );
    expect(shell.services.library.documents, isEmpty);
  });

  group('several draw.io files at once', () {
    FakePrompts prompts() => shell.prompts! as FakePrompts;

    PickedFile named(String name, [String? content]) => PickedFile(
      name: name,
      bytes: Uint8List.fromList(utf8.encode(content ?? drawio)),
    );

    test('each is a document, a bad one stops nothing, told once', () async {
      dialogs.drawios = [
        named('network.drawio'),
        named('notes.xml', 'not a diagram'),
        drawioFile('aws.drawio'),
        named('broken.drawio', '<mxfile><diagram>'),
        named('network.drawio'),
      ];
      expect(await shell.importDrawio(), isNull);
      await pumpEventQueue();
      final summary = prompts().summaries.single;
      expect(summary.imported, 3);
      expect(summary.total, 5);
      final l = lookupAppL10n(const Locale('en'));
      expect(
        [for (final f in summary.failures) describeNotice(l, f)],
        [
          '“notes.xml” is not a draw.io diagram.',
          '“broken.drawio” is damaged and could not be imported.',
        ],
      );
      expect(
        summary.warnings.any((w) => w.kind == ImportWarningKind.missingIcons),
        isTrue,
      );
      expect(
        [for (final e in shell.services.library.documents) e.title]..sort(),
        ['aws', 'network', 'network'],
      );
      expect(prompts().warnings, isNull, reason: 'one summary, no lists');
      expect(notices, isEmpty);
      expect(shell.sessions, isEmpty, reason: 'not a tab for each');
    });

    test('they go to the subject the home shows and open whole', () async {
      final subject = await shell.services.library.createSubject('Networks');
      shell.homeSubject.value = subject.id;
      dialogs.drawios = [named('a.drawio'), named('b.drawio')];
      await shell.importDrawio();
      final entries = shell.services.library.documents;
      expect(entries.map((e) => e.subject).toSet(), {subject.id});
      final s = (await shell.openLibraryDocument(entries.first.id))!;
      expect(documentJson(s.document), contains('Hello'));
      expect(s.isDirty, isFalse);
    });

    test('the open document stays open behind the home', () async {
      final open = shell.newDocument();
      dialogs.drawios = [named('a.drawio'), named('b.drawio')];
      await shell.importDrawio();
      expect(shell.sessions, [open]);
      expect(shell.active, isNull);
    });

    test('with nothing imported it stays where it was', () async {
      final open = shell.newDocument();
      dialogs.drawios = [named('a.xml', 'no'), named('b.xml', 'no')];
      await shell.importDrawio();
      expect(prompts().summaries.single.imported, 0);
      expect(shell.active, open);
      expect(shell.services.library.documents, isEmpty);
    });

    test('dropped together they ask nothing and tell once', () async {
      await shell.openDropped([
        for (final name in ['a.drawio', 'b.drawio'])
          OutsideItem(
            fileName: name,
            forms: {'application/octet-stream': named(name).bytes},
          ),
      ]);
      expect(prompts().summaries.single.imported, 2);
    });
  });

  test('icons of a library that is not here keep their ids', () async {
    dialogs.drawio = drawioFile('aws.drawio');
    final s = (await shell.importDrawio())!;
    final missing = [
      for (final n in s.document.allNodes.whereType<ShapeNode>())
        if (n.shape.startsWith('aws.')) n.shape,
    ];
    expect(missing, isNotEmpty);
    expect(missing.any(s.controller.shapes.has), isFalse);
    final warned = (shell.prompts! as FakePrompts).warnings!;
    final icons = warned.where((w) => w.kind == ImportWarningKind.missingIcons);
    expect(icons.map((w) => w.detail).toSet(), {'aws'});
    expect(icons.fold(0, (sum, w) => sum + w.count), missing.length);
  });

  test('with the library here, its icons come in as themselves', () async {
    await shell.services.packs.load();
    final added = await shell.services.packs.import('aws', [
      PackSourceZip('Icon-package.zip', awsDownload),
    ]);
    expect(added.ok, isTrue);
    dialogs.drawio = drawioFile('aws.drawio');
    final s = (await shell.importDrawio())!;
    final icons = [
      for (final n in s.document.allNodes.whereType<ShapeNode>())
        if (n.shape.startsWith('aws.')) n.shape,
    ];
    expect(icons, hasLength(11));
    expect(icons.where((id) => !s.controller.shapes.has(id)), isEmpty);
    final warned = (shell.prompts! as FakePrompts).warnings!;
    expect(
      warned.map((w) => w.kind),
      isNot(contains(ImportWarningKind.missingIcons)),
    );
  });

  test('an icon the added library lacks is named, not lost', () async {
    await shell.services.packs.load();
    await shell.services.packs.import('aws', [
      PackSourceZip('Icon-package.zip', awsZip),
    ]);
    dialogs.drawio = drawioFile('aws.drawio');
    final s = (await shell.importDrawio())!;
    final shapes = s.document.allNodes.whereType<ShapeNode>();
    expect(
      shapes.where((n) => n.shape == 'aws.simpleStorageService'),
      hasLength(1),
    );
    expect(
      shapes.where((n) => n.text.plainText == 'Send receipt'),
      hasLength(1),
    );
  });

  test('a file that is not a document says so', () async {
    dialogs.document = PickedFile(
      name: 'notes.board',
      bytes: Uint8List.fromList(utf8.encode('hello')),
      path: '/files/notes.board',
    );
    expect(await shell.openFile(), isNull);
    await pumpEventQueue();
    expect(
      notices.single,
      isA<OpenFailedNotice>().having(
        (n) => n.problem,
        'problem',
        OpenProblem.notABoardFile,
      ),
    );
  });

  test('saves as an external file, remembers it and reopens it', () async {
    final s = shell.newDocument(profile: BoardProfile.diagram);
    s.controller.insertShape('basic.rect');
    dialogs.saveLocation = '/files/plan.board';
    expect(await shell.saveAs(s), isTrue);
    expect(await fs.read('/files/plan.board'), isNotNull);
    expect(shell.services.settings.value.recentFiles, ['/files/plan.board']);
    final before = documentJson(s.document);
    expect(await shell.close(s), isTrue);

    final again = await shell.openPath('/files/plan.board');
    expect(documentJson(again!.document), before);
    expect(await shell.openPath('/files/plan.board'), same(again));
    expect(shell.sessions, hasLength(1));
  });

  test('a document whose save fails stays open', () async {
    final s = shell.newDocument(profile: BoardProfile.diagram);
    s.controller.insertShape('basic.rect');
    fs.failure = StateError('disk full');
    expect(await shell.close(s), isFalse);
    expect(shell.sessions, [s]);
    expect(s.isDirty, isTrue);
    await pumpEventQueue();
    expect(notices.last, isA<SaveFailedNotice>());
    fs.failure = null;
    expect(await shell.close(s), isTrue);
  });

  test('exports through the dialogs', () async {
    final s = shell.newDocument(profile: BoardProfile.diagram);
    s.controller.run(ShellCommand.exportSvg);
    s.controller.run(ShellCommand.exportPdf);
    await pumpEventQueue();
    expect(
      dialogs.exports.map((e) => e.$3),
      unorderedEquals([FileKind.svg, FileKind.pdf]),
    );
    expect(notices.whereType<ExportedNotice>(), hasLength(2));

    s.controller
      ..insertShape('basic.rect')
      ..run('page.add')
      ..insertShape('basic.ellipse')
      ..run(ShellCommand.exportDrawio);
    await pumpEventQueue();
    final (_, bytes, kind) = dialogs.exports.last;
    expect(kind, FileKind.drawio);
    final back = DrawioImporter.import(
      utf8.decode(bytes),
      shapes: s.controller.scene.shapes,
    ).document;
    expect(back.pages, hasLength(s.controller.document.pages.length));
    expect(back.pages.length, greaterThan(1));
  });

  test('library actions from the home screen', () async {
    final s = shell.newDocument(profile: BoardProfile.board);
    s.controller.insertShape('basic.rect');
    s.rename('Ideas');
    await shell.close(s);
    final library = shell.services.library;
    final id = library.documents.single.id;

    (shell.prompts! as FakePrompts).title = 'Better ideas';
    await shell.renameEntry(id);
    expect(library.entry(id)!.title, 'Better ideas');

    await shell.duplicateEntry(id);
    expect(
      library.documents.map((e) => e.title),
      containsAll(['Better ideas', 'Better ideas copy']),
    );

    final open = await shell.openLibraryDocument(id);
    expect(shell.active, open);
    await shell.trashEntry(id);
    expect(shell.sessions, isEmpty);
    expect(library.trash.single.id, id);

    final prompts = shell.prompts! as FakePrompts..deleteAnswer = false;
    await shell.deleteEntryForever(id);
    expect(prompts.deleteAsked, ['Better ideas']);
    expect(library.trash.single.id, id);
    prompts.deleteAnswer = true;
    await shell.deleteEntryForever(id);
    expect(library.trash, isEmpty);
    expect(library.entry(id), isNull);
  });

  test('global commands run from the home screen', () {
    expect(shell.active, isNull);
    expect(shell.canRun(ShellCommand.newDocument), isTrue);
    expect(shell.canRun(ShellCommand.save), isFalse);
    shell.run(ShellCommand.newDocument, 'diagram');
    expect(shell.active!.document.root.profile, BoardProfile.diagram);
    shell.run(ShellCommand.home);
    expect(shell.active, isNull);
    shell.run(ShellCommand.showDocument, 0);
    expect(shell.active, isNotNull);
  });
}

Map<String, Object?> _words(String text) => {
  K.text: RichText.plain(text).toJson(),
};
