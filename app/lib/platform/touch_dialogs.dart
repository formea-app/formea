library;

import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:image_picker/image_picker.dart' show ImagePicker;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../pdf/pdf_dialogs.dart';
import '../storage/storage_fs.dart';
import 'file_dialogs.dart';

abstract interface class ShareBridge {
  Future<bool> shareFile(String path, {required String mimeType});
}

abstract interface class PhotoBridge {
  Future<List<PickedFile>> pickPhotos();
}

final class SystemShareBridge implements ShareBridge {
  const SystemShareBridge();

  @override
  Future<bool> shareFile(String path, {required String mimeType}) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: mimeType)],
        sharePositionOrigin: sharePopoverOrigin(),
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }
}

Rect sharePopoverOrigin() {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final size = view.physicalSize / view.devicePixelRatio;
  return Rect.fromCenter(
    center: Offset(size.width / 2, 72),
    width: 2,
    height: 2,
  );
}

final class SystemPhotoBridge implements PhotoBridge {
  const SystemPhotoBridge();

  @override
  Future<List<PickedFile>> pickPhotos() async {
    final files = await ImagePicker().pickMultiImage();
    return [
      for (final f in files)
        PickedFile(name: f.name, bytes: await f.readAsBytes(), path: f.path),
    ];
  }
}

final class TouchFileDialogs
    implements FileDialogs, PdfDialogs, SvgDialogs, StreamingDialogs {
  TouchFileDialogs({
    required this.fs,
    required FileSelectorDialogs files,
    this.share = const SystemShareBridge(),
    this.photos = const SystemPhotoBridge(),
    Future<String> Function()? temporaryDirectory,
  }) : _files = files,
       _temporaryDirectory = temporaryDirectory ?? _systemTemporaryDirectory;

  final StorageFs fs;

  final ShareBridge share;

  final PhotoBridge photos;

  final FileSelectorDialogs _files;
  final Future<String> Function() _temporaryDirectory;

  static Future<String> _systemTemporaryDirectory() async =>
      (await getTemporaryDirectory()).path;

  @override
  void localize(String Function(FileKind kind) describe) =>
      _files.localize(describe);

  @override
  Future<PickedFile?> openDocument() => _files.openDocument();

  @override
  Future<List<PickedFile>> openDrawios() => _files.openDrawios();

  @override
  Future<PickedFile?> openPdf() => _files.openPdf();

  @override
  Future<List<PickedFile>> openZips() => _files.openZips();

  @override
  Future<List<PickedFile>> openSvgs() => _files.openSvgs();

  @override
  Future<List<PickedFile>> openImages() => photos.pickPhotos();

  @override
  bool get canChooseSaveLocation => false;

  @override
  Future<String?> chooseSaveLocation(String suggestedName) async => null;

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
    final folder = p.join(await _temporaryDirectory(), 'share');
    for (final old in await fs.list(folder)) {
      await fs.delete(p.join(folder, old));
    }
    final path = p.join(
      folder,
      '${safeFileName(suggestedName)}.${kind.extensions.first}',
    );
    await writePieces(fs, path, pieces);
    return share.shareFile(path, mimeType: kind.mimeType);
  }
}

String safeFileName(String name) {
  final cleaned = name
      .replaceAll(RegExp(r'[/\\:*?"<>|\x00-\x1f]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.isEmpty ? 'document' : cleaned;
}
