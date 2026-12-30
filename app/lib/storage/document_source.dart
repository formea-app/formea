library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:path/path.dart' as p;

import 'library_store.dart';
import 'storage_fs.dart';

final class SaveInfo {
  const SaveInfo({
    required this.title,
    required this.profile,
    this.preview,
    this.cover,
    this.coverColor,
  });

  factory SaveInfo.of(Document document, {Uint8List? preview}) {
    final root = document.root;
    final title = (root.title ?? '').trim();
    return SaveInfo(
      title: title.isEmpty ? null : title,
      profile: root.profile,
      preview: preview,
      cover: root.cover,
      coverColor: root.coverColor,
    );
  }

  final String? title;

  final BoardProfile profile;

  final Uint8List? preview;

  final String? cover;

  final ColorValue? coverColor;
}

abstract interface class DocumentSource {
  String get key;

  bool get isLibrary;

  bool get wantsPreview;

  String? get fileName;

  Future<Uint8List> read();

  Future<void> write(Uint8List bytes, SaveInfo info);
}

final class LibrarySource implements DocumentSource {
  LibrarySource(this.store, this.id, {this.fileUnder});

  final LibraryStore store;

  final String id;

  final String? fileUnder;

  LibrarySource filedUnder(String? subject) =>
      LibrarySource(store, id, fileUnder: subject);

  @override
  String get key => 'library:$id';

  @override
  bool get isLibrary => true;

  @override
  bool get wantsPreview => true;

  @override
  String? get fileName => null;

  @override
  Future<Uint8List> read() async {
    final b = await store.read(id);
    if (b == null) throw StateError('library document $id has no file');
    return b;
  }

  @override
  Future<void> write(Uint8List bytes, SaveInfo info) => store.save(
    id,
    bytes,
    title: info.title,
    profile: info.profile,
    preview: info.preview,
    cover: info.cover,
    coverColor: info.coverColor,
    fileUnder: fileUnder,
  );
}

final class FileSource implements DocumentSource {
  FileSource(this.fs, this.path);

  final StorageFs fs;

  final String path;

  @override
  String get key => 'file:${p.normalize(path)}';

  @override
  bool get isLibrary => false;

  @override
  bool get wantsPreview => false;

  @override
  String? get fileName => p.basenameWithoutExtension(path);

  @override
  Future<Uint8List> read() async {
    final b = await fs.read(path);
    if (b == null) throw StateError('no file at $path');
    return b;
  }

  @override
  Future<void> write(Uint8List bytes, SaveInfo info) =>
      fs.writeAtomic(path, bytes);
}
