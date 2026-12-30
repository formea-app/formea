library;

import 'dart:typed_data';

import 'package:board_io/board_io.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../brand.dart';
import '../pdf/pdf_dialogs.dart';
import '../storage/storage_fs.dart';

enum FileKind {
  board([BoardCodec.fileExtension, BoardCodec.legacyExtension]),

  drawio(['drawio', 'xml', 'svg', 'png']),

  image([
    'png',
    'jpg',
    'jpeg',
    'gif',
    'webp',
    'bmp',
    'heic',
    'heif',
    'tif',
    'tiff',
  ]),

  png(['png']),

  svg(['svg']),

  pdf(['pdf']),

  mp4(['mp4']),

  zip(['zip']);

  const FileKind(this.extensions);

  final List<String> extensions;

  List<String> get uniformTypes => switch (this) {
    FileKind.board => const ['public.data'],
    FileKind.drawio => const ['public.xml', 'public.data'],
    FileKind.image => const ['public.image'],
    FileKind.png => const ['public.png'],
    FileKind.svg => const ['public.svg-image'],
    FileKind.pdf => const ['com.adobe.pdf'],
    FileKind.mp4 => const ['public.mpeg-4'],
    FileKind.zip => const ['public.zip-archive'],
  };

  List<String> get pickerMimeTypes => switch (this) {
    FileKind.board || FileKind.drawio => const ['*/*'],
    FileKind.image => const ['image/*'],
    FileKind.png => const ['image/png'],
    FileKind.svg => const ['image/svg+xml'],
    FileKind.pdf => const ['application/pdf'],
    FileKind.mp4 => const ['video/mp4'],
    FileKind.zip => const ['application/zip'],
  };

  String get mimeType => switch (this) {
    FileKind.png => 'image/png',
    FileKind.svg => 'image/svg+xml',
    FileKind.pdf => 'application/pdf',
    FileKind.mp4 => 'video/mp4',
    FileKind.zip => 'application/zip',
    FileKind.image => 'image/*',
    FileKind.board || FileKind.drawio => 'application/octet-stream',
  };
}

final class PickedFile {
  const PickedFile({required this.name, required this.bytes, this.path});

  final String name;

  final Uint8List bytes;

  final String? path;

  String get extension => p.extension(name).replaceFirst('.', '').toLowerCase();
}

abstract interface class FileDialogs {
  Future<PickedFile?> openDocument();

  Future<List<PickedFile>> openDrawios();

  Future<List<PickedFile>> openImages();

  Future<List<PickedFile>> openZips();

  bool get canChooseSaveLocation;

  Future<String?> chooseSaveLocation(String suggestedName);

  Future<bool> saveExport(String suggestedName, Uint8List bytes, FileKind kind);

  void localize(String Function(FileKind kind) describe);
}

abstract interface class SvgDialogs {
  Future<List<PickedFile>> openSvgs();
}

abstract interface class StreamingDialogs {
  Future<bool> saveStream(
    String suggestedName,
    Stream<Uint8List> pieces,
    FileKind kind,
  );
}

Future<bool> saveInPieces(
  FileDialogs dialogs,
  String suggestedName,
  Stream<Uint8List> pieces,
  FileKind kind,
) async {
  if (dialogs is StreamingDialogs) {
    return (dialogs as StreamingDialogs).saveStream(
      suggestedName,
      pieces,
      kind,
    );
  }
  return dialogs.saveExport(suggestedName, await joinPieces(pieces), kind);
}

Future<Uint8List> joinPieces(Stream<Uint8List> pieces) async {
  final all = BytesBuilder(copy: false);
  await pieces.forEach(all.add);
  return all.takeBytes();
}

Future<void> writePieces(
  StorageFs fs,
  String path,
  Stream<Uint8List> pieces,
) async => fs is StreamingStorageFs
    ? fs.writeStream(path, pieces)
    : fs.writeAtomic(path, await joinPieces(pieces));

final class FileSelectorDialogs
    implements FileDialogs, PdfDialogs, SvgDialogs, StreamingDialogs {
  FileSelectorDialogs(this.fs);

  final StorageFs? fs;

  String Function(FileKind kind) _describe = _defaultDescription;

  static String _defaultDescription(FileKind kind) => switch (kind) {
    FileKind.board => AppBrand.fileTypeLabel,
    FileKind.drawio => 'draw.io',
    _ => kind.name.toUpperCase(),
  };

  @override
  void localize(String Function(FileKind kind) describe) =>
      _describe = describe;

  XTypeGroup _group(FileKind kind) {
    final platform = kIsWeb ? null : defaultTargetPlatform;
    return XTypeGroup(
      label: _describe(kind),
      extensions: kind.extensions,
      uniformTypeIdentifiers: platform == TargetPlatform.iOS
          ? kind.uniformTypes
          : null,
      mimeTypes: platform == TargetPlatform.android
          ? kind.pickerMimeTypes
          : null,
    );
  }

  Future<PickedFile?> _open(List<XTypeGroup> groups) async {
    final f = await openFile(acceptedTypeGroups: groups);
    if (f == null) return null;
    return PickedFile(
      name: f.name,
      bytes: await f.readAsBytes(),
      path: kIsWeb ? null : f.path,
    );
  }

  @override
  Future<PickedFile?> openDocument() => _open([
    _group(FileKind.board),
    _group(FileKind.drawio),
    _group(FileKind.pdf),
  ]);

  @override
  Future<List<PickedFile>> openDrawios() => _openMany(FileKind.drawio);

  @override
  Future<PickedFile?> openPdf() => _open([_group(FileKind.pdf)]);

  Future<List<PickedFile>> _openMany(FileKind kind) async {
    final files = await openFiles(acceptedTypeGroups: [_group(kind)]);
    return [
      for (final f in files)
        PickedFile(
          name: f.name,
          bytes: await f.readAsBytes(),
          path: kIsWeb ? null : f.path,
        ),
    ];
  }

  @override
  Future<List<PickedFile>> openImages() => _openMany(FileKind.image);

  @override
  Future<List<PickedFile>> openZips() => _openMany(FileKind.zip);

  @override
  Future<List<PickedFile>> openSvgs() => _openMany(FileKind.svg);

  @override
  bool get canChooseSaveLocation => !kIsWeb && fs != null;

  @override
  Future<String?> chooseSaveLocation(String suggestedName) async {
    if (!canChooseSaveLocation) return null;
    final loc = await getSaveLocation(
      acceptedTypeGroups: [_group(FileKind.board)],
      suggestedName: '$suggestedName.${BoardCodec.fileExtension}',
      canCreateDirectories: true,
    );
    if (loc == null) return null;
    final path = loc.path;
    return p.extension(path).isEmpty
        ? '$path.${BoardCodec.fileExtension}'
        : path;
  }

  @override
  Future<bool> saveExport(
    String suggestedName,
    Uint8List bytes,
    FileKind kind,
  ) => saveStream(suggestedName, Stream.value(bytes), kind);

  @override
  Future<bool> saveStream(
    String suggestedName,
    Stream<Uint8List> pieces,
    FileKind kind,
  ) async {
    final name = '$suggestedName.${kind.extensions.first}';
    if (kIsWeb || fs == null) {
      final bytes = await joinPieces(pieces);
      await XFile.fromData(bytes, name: name).saveTo(name);
      return true;
    }
    final loc = await getSaveLocation(
      acceptedTypeGroups: [_group(kind)],
      suggestedName: name,
      canCreateDirectories: true,
    );
    if (loc == null) return false;
    var path = loc.path;
    if (p.extension(path).isEmpty) path = '$path.${kind.extensions.first}';
    await writePieces(fs!, path, pieces);
    return true;
  }
}
