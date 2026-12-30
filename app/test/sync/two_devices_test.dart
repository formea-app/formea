import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/platform/image_normalizer.dart';
import 'package:board_app/platform/system_clipboard.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/session/session_env.dart';
import 'package:board_app/shell/shortcuts.dart';
import 'package:board_app/storage/document_source.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_app/sync/board_ops.dart' show replayBoard;
import 'package:board_app/sync/cloud_sync.dart';
import 'package:board_app/sync/sync_links.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' show StoredAsset;
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_sync/board_sync.dart' show RemoteBatch;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';
import '../support/fake_sync_server.dart';
import '../support/fakes.dart';

final class Device {
  Device._(this.library, this.links, this.account, this.sync, this.env);

  static Future<Device> make(
    FakeCloud cloud,
    ManualClock clock,
    String email, {
    required bool newAccount,
  }) async {
    final fs = MemoryStorageFs();
    final library = await LibraryStore.open(fs, '/library', now: clock.now);
    final links = await SyncLinks.open(fs, '/support/cloud');
    final account = cloud.account();
    final name = email.split('@').first;
    final problem = newAccount
        ? await account.signUp(
            name: name,
            email: email,
            password: 'long password',
          )
        : await account.signIn(email: email, password: 'long password');
    expect(problem, isNull);
    final sync = CloudSync(
      account: account,
      library: library,
      links: links,
      clock: clock,
    )..start();
    final env = SessionEnv(
      clock: clock,
      clipboard: MemoryClipboard(),
      normalizer: const CodecImageNormalizer(),
      renderer: FakeRenderer(),
      shortcuts: appShortcutTable,
    );
    return Device._(library, links, account, sync, env);
  }

  final LibraryStore library;
  final SyncLinks links;
  final CloudAccount account;
  final CloudSync sync;
  final SessionEnv env;

  Future<(String, DocumentSession)> create() async {
    final id = library.newId();
    final s = DocumentSession(
      document: Document.blank(profile: BoardProfile.diagram),
      source: LibrarySource(library, id),
      env: env,
    );
    s.controller.insertShape('basic.rect');
    expect(await s.save(), isTrue);
    sync.attach(s, id);
    return (id, s);
  }

  Future<DocumentSession> open(String id) async {
    await sync.beforeOpen(id);
    final file = BoardCodec.decode((await library.read(id))!);
    final s = DocumentSession(
      document: file.document,
      source: LibrarySource(library, id),
      env: env,
      assets: file.assets,
      manifest: file.manifest,
    );
    sync.attach(s, id);
    return s;
  }

  Future<void> close(DocumentSession s) async {
    expect(await s.close(), isTrue);
    await sync.detach(s);
    s.dispose();
  }

  Future<BoardFile> file(String id) async =>
      BoardCodec.decode((await library.read(id))!);

  String get only => library.documents.single.id;

  void dispose() => sync.dispose();
}

Future<void> settle() async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

int shapesOf(Document d) => d.toNodeList().whereType<ShapeNode>().length;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCloud cloud;
  late FakeSyncServer server;
  late ManualClock clock;

  setUp(() {
    cloud = FakeCloud();
    server = FakeSyncServer(cloud);
    clock = ManualClock();
  });

  Future<void> run([Duration total = const Duration(seconds: 12)]) async {
    const step = Duration(milliseconds: 500);
    for (var t = Duration.zero; t < total; t += step) {
      clock.advance(step);
      await settle();
    }
  }

  Future<(Device, Device)> twoDevices() async {
    final a = await Device.make(cloud, clock, 'ana@x.io', newAccount: true);
    server.plus.add(cloud.ids['ana@x.io']!);
    final b = await Device.make(cloud, clock, 'ana@x.io', newAccount: false);
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    return (a, b);
  }

  test('a document made on one device appears on the other', () async {
    final (a, b) = await twoDevices();
    final (id, s) = await a.create();
    await a.sync.syncNow();
    await run();
    expect(a.sync.linkOf(id), isNotNull);
    expect(a.sync.state, CloudSyncState.synced);

    await b.sync.syncNow();
    final there = await b.file(b.only);
    expect(documentJson(there.document), documentJson(s.document));
    expect(b.sync.linkOf(b.only)!.board, a.sync.linkOf(id)!.board);
    await a.close(s);
  });

  test('edits on both devices converge, open and closed', () async {
    final (a, b) = await twoDevices();
    final (id, sa) = await a.create();
    await a.sync.syncNow();
    await run();
    await b.sync.syncNow();
    final idB = b.only;

    final sb = await b.open(idB);
    a.sync.show(id);
    b.sync.show(idB);
    sa.controller.insertShape('basic.ellipse');
    sb.controller.insertShape('basic.diamond');
    await run();
    expect(shapesOf(sa.document), 3);
    expect(documentJson(sa.document), documentJson(sb.document));
    expect(
      documentJson((await b.file(idB)).document),
      documentJson(sb.document),
    );

    await b.close(sb);
    sa.controller.insertShape('basic.rect');
    await run();
    await b.sync.syncNow();
    expect(
      documentJson((await b.file(idB)).document),
      documentJson(sa.document),
    );
    await a.close(sa);
  });

  test('work done offline is kept and arrives later', () async {
    final (a, b) = await twoDevices();
    final (id, sa) = await a.create();
    await a.sync.syncNow();
    await run();
    await b.sync.syncNow();

    cloud.offline = true;
    sa.controller.insertShape('basic.ellipse');
    await run();
    expect(a.sync.state, CloudSyncState.offline);
    expect(shapesOf((await a.file(id)).document), 2);
    await a.close(sa);

    cloud.offline = false;
    await a.sync.syncNow();
    await b.sync.syncNow();
    expect(a.sync.state, CloudSyncState.synced);
    expect(
      documentJson((await b.file(b.only)).document),
      documentJson((await a.file(id)).document),
    );
  });

  test('what is typed over in a draw.io diagram is not in the state of the '
      'project, offline work included, and undo gives it back', () async {
    final (a, b) = await twoDevices();
    final id = a.library.newId();
    final s = DocumentSession(
      document: DrawioImporter.import(
        '<mxfile><diagram id="p" name="One"><mxGraphModel><root>'
        '<mxCell id="0"/><mxCell id="1" parent="0"/>'
        '<mxCell id="a" value="hunter2" vertex="1" parent="1"><mxGeometry '
        'width="120" height="60" as="geometry"/></mxCell>'
        '</root></mxGraphModel></diagram></mxfile>',
        shapes: StandardShapes.registry(),
      ).document,
      source: LibrarySource(a.library, id),
      env: a.env,
      needsSave: true,
    );
    expect(await s.save(), isTrue);
    a.sync.attach(s, id);
    await a.sync.syncNow();
    await run();
    bool there() => jsonEncode([
      for (final n in replayBoard([
        for (final batch in server.boards.values.single.log)
          RemoteBatch.fromJson(batch),
      ]).allNodes)
        n.toJson(),
    ]).contains('hunter2');
    expect(there(), isTrue);

    final node = s.document.allNodes.whereType<ShapeNode>().single.id;
    s.controller.apply([
      UpdateOp(node, {K.text: RichText.plain('changed').toJson()}),
    ], label: 'Text');
    await run();
    expect(there(), isFalse);
    s.controller.undo();
    await run();
    expect(there(), isTrue);

    cloud.offline = true;
    s.controller.redo();
    await run();
    await a.close(s);
    cloud.offline = false;
    await a.sync.syncNow();
    expect(there(), isFalse);
    await b.sync.syncNow();
    expect(
      jsonEncode([
        for (final n in (await b.file(b.only)).document.allNodes) n.toJson(),
      ]),
      isNot(contains('hunter2')),
    );
  });

  test('a file goes with its document, with exactly its bytes', () async {
    final (a, b) = await twoDevices();
    final (id, sa) = await a.create();
    final png = Uint8List.fromList(List.generate(2048, (i) => (i * 7) % 256));
    final asset = assetIdOf(png);
    sa.assets.put(StoredAsset(id: asset, bytes: png, mime: 'image/png'));
    sa.controller.insertImage(asset, width: 64, height: 32);
    await a.sync.syncNow();
    await run();
    expect(server.boards.values.single.files[asset]!.bytes, png);

    await b.sync.syncNow();
    final there = await b.file(b.only);
    expect(there.assets[asset]!.bytes, png);
    await a.close(sa);
  });

  test('without Formea+ nothing new goes up and nothing is lost', () async {
    final (a, b) = await twoDevices();
    final (first, s1) = await a.create();
    await a.sync.syncNow();
    await run();
    await a.close(s1);

    server.plus.clear();
    final (second, s2) = await a.create();
    s2.controller.insertShape('basic.ellipse');
    await a.sync.syncNow();
    await run();
    expect(a.sync.state, CloudSyncState.needsPlus);
    expect(a.sync.linkOf(second), isNull);
    expect(server.boards, hasLength(1));
    expect(a.library.documents.map((e) => e.id), containsAll([first, second]));
    await a.close(s2);
    final again = await a.open(first);
    again.controller.insertShape('basic.diamond');
    await a.close(again);
    expect(shapesOf((await a.file(first)).document), 2);

    server.plus.add(cloud.ids['ana@x.io']!);
    await a.sync.syncNow();
    await a.sync.syncNow();
    expect(server.boards, hasLength(2));
    await b.sync.syncNow();
    expect(b.library.documents, hasLength(2));
  });

  test('a link brings a free guest in; leaving and deleting keep the '
      'documents', () async {
    final (a, _) = await twoDevices();
    final (id, sa) = await a.create();
    await a.sync.syncNow();
    await run();
    await a.close(sa);

    final invite = await a.sync.createInvite(id, CloudRole.editor);
    expect(invite.problem, isNull);
    final link = invite.value!;
    expect(link.fragment, hasLength(64));

    final guest = await Device.make(cloud, clock, 'bo@x.io', newAccount: true);
    addTearDown(guest.dispose);
    expect((await guest.sync.join('Join me: $link')).problem, isNull);
    await guest.sync.syncNow();
    expect(guest.library.documents, hasLength(1));
    expect(guest.sync.linkOf(guest.only)!.role, CloudRole.editor);
    expect(guest.sync.state, CloudSyncState.needsPlus);

    final sg = await guest.open(guest.only);
    sg.controller.insertShape('basic.ellipse');
    await run();
    await guest.close(sg);
    await a.sync.syncNow();
    expect(shapesOf((await a.file(id)).document), 2);

    final people = (await a.sync.people(id)).value!;
    expect(people.map((p) => p.name), ['ana', 'bo']);
    expect(people.first.isMe, isTrue);

    expect(await guest.sync.leave(guest.only), isNull);
    expect(guest.sync.linkOf(guest.only), isNull);
    expect(guest.sync.isLocalOnly(guest.only), isTrue);
    expect(shapesOf((await guest.file(guest.only)).document), 2);
    await guest.sync.syncNow();
    expect(guest.library.documents, hasLength(1));

    expect(await a.sync.deleteCloudCopy(id), isNull);
    expect(server.boards, isEmpty);
    expect(a.sync.linkOf(id), isNull);
    await a.sync.syncNow();
    expect(server.boards, isEmpty, reason: 'not uploaded again');
    expect(shapesOf((await a.file(id)).document), 2);
  });

  test('a document kept on the device goes to the cloud when shared, even '
      'during a look at the cloud that already passed it by', () async {
    final (a, b) = await twoDevices();
    final (_, sa) = await a.create();
    await a.sync.syncNow();
    await run();
    await b.sync.syncNow();
    final seq = server.boards.values.single.seq;
    sa.controller.insertShape('basic.ellipse');
    await settle();
    expect(server.boards.values.single.seq, greaterThan(seq));
    final (id, sb) = await b.create();
    await b.links.setLocalOnly(id, true);

    final reached = Completer<void>();
    final release = Completer<void>();
    final serve = cloud.more!;
    cloud.more = (r, user) async {
      if (r.url.path.endsWith('/sync_since') && !release.isCompleted) {
        if (!reached.isCompleted) reached.complete();
        await release.future;
      }
      return serve(r, user);
    };
    final look = b.sync.syncNow();
    await reached.future;

    final put = b.sync.ensureInCloud(id);
    await settle();
    release.complete();
    final got = await put;
    await look;
    expect(got.problem, isNull);
    expect(got.value!.role, CloudRole.owner);
    expect(b.sync.linkOf(id), isNotNull);
    await run();
    expect(server.boards, hasLength(2));
    await a.close(sa);
    await b.close(sb);
  });

  test('a project deleted elsewhere is let go with a notice', () async {
    final (a, b) = await twoDevices();
    final (id, sa) = await a.create();
    await a.sync.syncNow();
    await run();
    await a.close(sa);
    await b.sync.syncNow();
    final notices = <CloudNotice>[];
    b.sync.notices.listen(notices.add);

    expect(await a.sync.deleteCloudCopy(id), isNull);
    await b.sync.syncNow();
    await settle();
    expect(b.library.documents, hasLength(1));
    expect(b.sync.linkOf(b.only), isNull);
    expect(notices.single.kind, CloudNoticeKind.removed);
  });
}
