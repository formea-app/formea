library;

import 'dart:typed_data';

import 'package:board_io/board_io.dart';

import '../pdf/backdrop_export.dart';
import '../platform/file_dialogs.dart';
import 'document_session.dart';
import 'renderer.dart';

Future<Uint8List?> pagePicture(
  DocumentRenderer renderer,
  DocumentSession session,
  FileKind kind, {
  required bool carry,
}) async {
  final c = session.controller;
  final assets = session.usedAssets();
  final svg = kind == FileKind.svg;
  final backdrops = svg || carry
      ? await exportBackdrops(c.document, session.backdrops, only: c.pageId)
      : const <BackdropRef, Uint8List>{};
  if (svg) {
    return renderer.pageSvg(c, assets, backdrops: backdrops, carry: carry);
  }
  final png = await renderer.pagePng(
    c,
    session.images,
    backdrops: session.backdrops,
  );
  if (png == null || !carry) return png;
  final page = carriedPage(
    c.scene,
    c.pageId,
    assets: assets,
    backdrops: backdrops,
  );
  return page == null ? png : pngWithDocument(png, page);
}
