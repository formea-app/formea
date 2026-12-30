library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import 'outside_limits.dart';
import 'outside_plan.dart';
import 'plan_builder.dart';
import 'plan_layout.dart';
import 'sniff/sniffed_image.dart';

({double w, double h}) landingSize(double w, double h, OutsideOptions o) {
  double cap(double side) => side.isFinite && side > 0
      ? side * OutsideLimits.viewportShare
      : double.infinity;
  final scale = math.min(
    1.0,
    math.min(cap(o.viewportWidth) / w, cap(o.viewportHeight) / h),
  );
  return (w: math.max(1.0, w * scale), h: math.max(1.0, h * scale));
}

bool addImagePiece(
  PlanBuilder builder,
  Uint8List bytes,
  SniffedImage image, {
  String? name,
  String? fileName,
}) {
  final natural = image.naturalSize!;
  final asset = AssetBlob.fromBytes(
    bytes,
    mime: image.type.mime,
    name: fileName,
  );
  if (!builder.addAsset(asset)) return false;
  final size = landingSize(natural.w, natural.h, builder.options);
  builder.addPiece(
    PlanPiece(
      nodes: [
        {
          K.id: builder.newId(),
          K.kind: NodeKind.image,
          ...ImageNode.createProps(
            w: size.w,
            h: size.h,
            asset: asset.id,
            name: name,
            alt: name,
          ),
        },
      ],
      size: PieceSize(size.w, size.h),
    ),
  );
  return true;
}
