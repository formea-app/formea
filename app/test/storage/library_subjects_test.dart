import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart' show CoverDesigns;
import 'package:flutter_test/flutter_test.dart';

Uint8List _bytes(String title, BoardProfile profile) {
  final doc = Document.blank(profile: profile)
    ..apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: title}),
      ]),
    );
  return BoardCodec.encode(doc, modifiedAt: DateTime.utc(2026));
}

void main() {
  late MemoryStorageFs fs;
  late DateTime now;

  setUp(() {
    fs = MemoryStorageFs();
    now = DateTime.utc(2026, 12, 8, 9);
  });

  Future<LibraryStore> open() => LibraryStore.open(fs, '/lib', now: () => now);

  Future<String> add(
    LibraryStore store,
    String title, {
    BoardProfile profile = BoardProfile.notebook,
    String? cover,
    ColorValue? coverColor,
    String? fileUnder,
  }) async {
    final id = store.newId();
    await store.save(
      id,
      _bytes(title, profile),
      title: title,
      profile: profile,
      cover: cover,
      coverColor: coverColor,
      fileUnder: fileUnder,
    );
    return id;
  }

  Future<Map<String, Object?>> index() async =>
      jsonDecode(utf8.decode((await fs.read('/lib/index.json'))!))
          as Map<String, Object?>;

  test('an index written before subjects and covers loads unchanged', () async {
    final old = {
      'version': 1,
      'entries': [
        {
          'id': 'doc1',
          'title': 'Plan',
          'profile': 'diagram',
          'createdAt': '2026-01-01T09:00:00.000Z',
          'modifiedAt': '2026-01-02T09:00:00.000Z',
          'favorite': true,
        },
      ],
    };
    final text = const JsonEncoder.withIndent('  ').convert(old);
    await fs.writeAtomic('/lib/index.json', utf8.encode(text));
    final store = await open();
    final e = store.entry('doc1')!;
    expect(e.title, 'Plan');
    expect(e.favorite, isTrue);
    expect(e.cover, isNull);
    expect(e.coverColor, isNull);
    expect(e.subject, isNull);
    expect(store.subjects, isEmpty);
    await store.setFavorite('doc1', true);
    final written = await index();
    expect(written.containsKey('subjects'), isFalse);
    expect(
      (written['entries']! as List<Object?>).single,
      (old['entries']! as List<Object?>).single,
    );
  });

  test('covers and subjects survive a restart', () async {
    final store = await open();
    final maths = await store.createSubject(
      ' Maths ',
      icon: SubjectIcons.calculator,
    );
    expect(maths.name, 'Maths');
    expect(maths.color, CoverDesigns.palette.first);
    final id = await add(
      store,
      'Calculus',
      cover: 'mountains',
      coverColor: CoverDesigns.palette[2],
      fileUnder: maths.id,
    );
    final again = await open();
    final e = again.entry(id)!;
    expect(e.cover, 'mountains');
    expect(e.coverColor, CoverDesigns.palette[2]);
    expect(e.subject, maths.id);
    expect(again.subjects, [maths]);
    expect(again.subjectOf(e), maths);
    expect(again.documentsIn(maths.id).single.id, id);
  });

  test('a save files only a new document, and only under a subject', () async {
    final store = await open();
    final s = await store.createSubject('History');
    final id = await add(store, 'Notes', fileUnder: s.id);
    expect(store.entry(id)!.subject, s.id);
    await store.save(
      id,
      _bytes('Notes', BoardProfile.notebook),
      title: 'Notes',
      profile: BoardProfile.notebook,
      fileUnder: null,
    );
    expect(store.entry(id)!.subject, s.id);
    final other = await add(store, 'Loose', fileUnder: 'gone');
    expect(store.entry(other)!.subject, isNull);
    await store.save(
      id,
      _bytes('Notes', BoardProfile.notebook),
      title: 'Notes',
      profile: BoardProfile.notebook,
      cover: 'linen',
    );
    await store.save(
      id,
      _bytes('Notes', BoardProfile.notebook),
      title: 'Notes',
      profile: BoardProfile.notebook,
    );
    expect(store.entry(id)!.cover, isNull);
  });

  test('every subject operation writes through, in creation order', () async {
    final store = await open();
    final a = await store.createSubject('Maths');
    final b = await store.createSubject('History');
    final c = await store.createSubject('Chemistry');
    expect(store.subjects.map((s) => s.name), [
      'Maths',
      'History',
      'Chemistry',
    ]);
    expect({a.color, b.color, c.color}, hasLength(3));
    expect(store.nextSubjectColor(), CoverDesigns.palette[3]);

    await store.renameSubject(b.id, 'World history');
    await store.recolorSubject(b.id, CoverDesigns.palette[4]);
    await store.setSubjectIcon(b.id, SubjectIcons.landmark);
    await store.updateSubject(
      c.id,
      name: 'Organic chemistry',
      icon: SubjectIcons.flask,
    );
    expect(() => store.renameSubject(a.id, '   '), throwsArgumentError);
    await expectLater(store.renameSubject('nope', 'X'), throwsStateError);

    final again = await open();
    final history = again.subject(b.id)!;
    expect(history.name, 'World history');
    expect(history.color, CoverDesigns.palette[4]);
    expect(history.icon, SubjectIcons.landmark);
    expect(again.subject(c.id)!.name, 'Organic chemistry');
    expect(again.subject(c.id)!.icon, SubjectIcons.flask);
    expect(again.subjects.map((s) => s.id), [a.id, b.id, c.id]);
  });

  test('moving a document between subjects and out of them', () async {
    final store = await open();
    final a = await store.createSubject('Maths');
    final b = await store.createSubject('Physics');
    final id = await add(store, 'Vectors', profile: BoardProfile.sketch);
    await store.setEntrySubject(id, a.id);
    expect(store.documentsIn(a.id).single.id, id);
    await store.setEntrySubject(id, b.id);
    expect(store.documentsIn(a.id), isEmpty);
    expect(store.documentsIn(b.id).single.id, id);
    await store.setEntrySubject(id, 'unknown');
    expect(store.entry(id)!.subject, isNull);
    await store.setEntrySubject(id, b.id);
    await store.setEntrySubject(id, null);
    expect(store.entry(id)!.subject, isNull);
    expect(store.documentsIn(null).single.id, id);
  });

  test('deleting a subject unfiles its documents and deletes none', () async {
    final store = await open();
    final s = await store.createSubject('Biology', icon: SubjectIcons.leaf);
    final keep = await add(store, 'Cells', fileUnder: s.id);
    final trashed = await add(store, 'Old', fileUnder: s.id);
    await store.moveToTrash(trashed);
    await store.deleteSubject(s.id);
    expect(store.subjects, isEmpty);
    expect(store.entry(keep), isNotNull);
    expect(store.entry(keep)!.subject, isNull);
    expect(store.entry(trashed)!.subject, isNull);
    expect(store.entry(trashed)!.isTrashed, isTrue);
    await expectLater(store.deleteSubject(s.id), throwsStateError);
    final again = await open();
    expect(again.documents.single.id, keep);
    expect(again.trash.single.id, trashed);
    expect((await index()).containsKey('subjects'), isFalse);
  });

  test('a damaged subject list loses only the damaged subjects', () async {
    final text = jsonEncode({
      'version': 1,
      'entries': <Object?>[],
      'subjects': [
        {'id': 'ok1', 'name': 'Art', 'color': '#D6409F', 'icon': 'palette'},
        {'id': 'ok2', 'name': 'Future', 'icon': 'rocket'},
        {'id': 'bad id!', 'name': 'X'},
        {'id': 'ok3', 'name': '  '},
        {'id': 'ok1', 'name': 'Duplicate'},
        'nonsense',
      ],
    });
    await fs.writeAtomic('/lib/index.json', utf8.encode(text));
    final store = await open();
    expect(store.subjects.map((s) => s.id), ['ok1', 'ok2']);
    expect(store.subject('ok1')!.icon, SubjectIcons.palette);
    expect(store.subject('ok2')!.icon, 'rocket');
    expect(SubjectIcons.resolve(store.subject('ok2')!.icon), SubjectIcons.book);
    expect(store.subject('ok2')!.color, CoverDesigns.palette.first);
  });
}
