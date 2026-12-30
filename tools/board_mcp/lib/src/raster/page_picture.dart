library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart' show usedAssetBlobs;
import 'package:board_io/draw.dart';
import 'package:image/image.dart' as img;

import '../session.dart';
import 'page_painter.dart';

typedef PagePicture = ({
  Uint8List bytes,
  String mime,
  int width,
  int height,
  Rect2 area,
  double scale,
  bool empty,
  bool backdropMissing,
  int undecodedImages,
  bool approximatedText,
});

const double _maxScale = 4;

PagePicture renderPagePicture(
  DocSession session,
  PageNode page, {
  Rect2? area,
  required int maxSide,
  required int maxBytes,
}) {
  final document = session.document;
  final assets = usedAssetBlobs(document, session.file.assets);
  final backdrops = <BackdropRef, Uint8List>{};
  var backdropMissing = false;
  if (page.paperAsset case final id?) {
    final blob = session.file.assets[id];
    if (blob != null &&
        (blob.mime == 'image/png' || blob.mime == 'image/jpeg')) {
      backdrops[BackdropRef(id, page.paperAssetPage)] = blob.bytes;
    } else {
      backdropMissing = true;
    }
  }
  final drawing = buildDrawPage(
    session.scene,
    ExportRegion(page.id, area: area),
    assets: assets,
    backdrops: backdrops,
  );
  final target = drawing.area;
  final empty = drawing.nodes.isEmpty && drawing.paper.isEmpty;
  final scale = math.min(
    _maxScale,
    maxSide / math.max(target.width, target.height),
  );
  final width = math.max(1, (target.width * scale).round());
  final height = math.max(1, (target.height * scale).round());
  final painter = PagePainter(width, height)
    ..paint(
      drawing,
      Affine2(scale, 0, 0, scale, -target.left * scale, -target.top * scale),
    );

  final rgba = painter.surface.rgba;
  final rgb = Uint8List(width * height * 3);
  for (var i = 0, o = 0; i < rgba.length; i += 4, o += 3) {
    rgb[o] = rgba[i];
    rgb[o + 1] = rgba[i + 1];
    rgb[o + 2] = rgba[i + 2];
  }
  var image = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: rgb.buffer,
    numChannels: 3,
  );
  var bytes = img.encodePng(image, level: 6);
  var mime = 'image/png';
  var quality = 85;
  while (bytes.length > maxBytes) {
    bytes = img.encodeJpg(image, quality: quality);
    mime = 'image/jpeg';
    if (bytes.length <= maxBytes) break;
    if (quality > 65) {
      quality -= 10;
    } else if (image.width > 240) {
      image = img.copyResize(
        image,
        width: (image.width * 0.75).round(),
        interpolation: img.Interpolation.average,
      );
    } else {
      break;
    }
  }
  return (
    bytes: bytes,
    mime: mime,
    width: image.width,
    height: image.height,
    area: target,
    scale: image.width / target.width,
    empty: empty,
    backdropMissing: backdropMissing,
    undecodedImages: painter.undecodedImages,
    approximatedText: painter.approximatedText,
  );
}
