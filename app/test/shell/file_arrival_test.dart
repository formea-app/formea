import 'package:board_app/app/app_services.dart';
import 'package:board_app/app/boards_app.dart';
import 'package:board_app/platform/opened_files.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart' show frames;
import '../support/fakes.dart';

Uint8List _file(String title, {required String page}) {
  final doc = Document.blank(pageName: page)
    ..apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: title}),
      ]),
    );
  return BoardCodec.encode(doc, modifiedAt: DateTime(2026));
}

Future<Object?> _arrive(WidgetTester tester, Map<String, Object?> file) async {
  const codec = StandardMethodCodec();
  Object? answer;
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    openedFilesChannel.name,
    codec.encodeMethodCall(MethodCall('open', file)),
    (reply) => answer = reply == null ? null : codec.decodeEnvelope(reply),
  );
  await frames(tester, 20);
  return answer;
}

Future<(AppServices, ShellController, List<MethodCall>)> _app(
  WidgetTester tester, {
  MemoryStorageFs? fs,
  bool welcome = false,
}) async {
  final said = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    openedFilesChannel,
    (call) async {
      said.add(call);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      openedFilesChannel,
      null,
    ),
  );
  final services = await memoryServices(fs: fs, welcome: welcome);
  final shell = ShellController(services);
  addTearDown(shell.dispose);
  await tester.pumpWidget(BoardsApp(services: services, shell: shell));
  await frames(tester, 20);
  return (services, shell, said);
}

String? _pageOf(Document doc) => doc.pages.first.name;

void main() {
  testWidgets('the host is told when the app listens', (tester) async {
    final (_, _, said) = await _app(tester);
    expect(said.map((c) => c.method), ['ready']);
  });

  testWidgets('a received document opens as one of the library, and another '
      'with its name stays as it was', (tester) async {
    final (services, shell, _) = await _app(tester);
    final first = await _arrive(tester, {
      'name': 'Physics.formea',
      'bytes': _file('Physics', page: 'mine'),
    });
    expect(first, isTrue);
    expect(shell.active, isNotNull);
    expect(_pageOf(shell.active!.document), 'mine');
    final mine = services.library.documents.single;

    await _arrive(tester, {
      'name': 'Physics.formea',
      'bytes': _file('Physics', page: 'theirs'),
    });
    expect(_pageOf(shell.active!.document), 'theirs');
    final entries = services.library.documents;
    expect(entries.map((e) => e.title), ['Physics', 'Physics']);
    final kept = BoardCodec.decode((await services.library.read(mine.id))!);
    expect(_pageOf(kept.document), 'mine');
  });

  testWidgets('on a Mac the file is edited where it is', (tester) async {
    final fs = MemoryStorageFs();
    await fs.writeAtomic('/in/Physics.formea', _file('Physics', page: 'there'));
    final (services, shell, _) = await _app(tester, fs: fs);
    final done = await _arrive(tester, {
      'name': 'Physics.formea',
      'path': '/in/Physics.formea',
    });
    expect(done, isTrue);
    expect(_pageOf(shell.active!.document), 'there');
    expect(services.library.documents, isEmpty);
  });

  testWidgets('what is no document, or cannot be read, is told', (
    tester,
  ) async {
    final (_, shell, _) = await _app(tester);
    final told = <OpenProblem>[];
    final sub = shell.notices.listen((n) {
      if (n is OpenFailedNotice) told.add(n.problem);
    });
    addTearDown(sub.cancel);
    expect(
      await _arrive(tester, {
        'name': 'notes.bin',
        'bytes': Uint8List.fromList([1, 2, 3, 4, 5]),
      }),
      isFalse,
    );
    expect(await _arrive(tester, {'name': 'gone.formea'}), isFalse);
    expect(told, [OpenProblem.notABoardFile, OpenProblem.unreadable]);
    expect(shell.active, isNull);
    await tester.pump(const Duration(seconds: 10));
  });
}
