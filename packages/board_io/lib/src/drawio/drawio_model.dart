library;

import 'package:board_core/board_core.dart';

import 'drawio_xml.dart';

final class RawGeometry {
  double x = 0;

  double y = 0;

  double width = 0;

  double height = 0;

  bool relative = false;

  final List<Vec2> points = [];

  Vec2? sourcePoint;

  Vec2? targetPoint;

  Vec2? offset;
}

final class RawCell {
  RawCell(this.id, this.index);

  final String id;

  final int index;

  String? parent;

  String value = '';

  String style = '';

  bool vertex = false;

  bool edge = false;

  String? source;

  String? target;

  bool visible = true;

  bool collapsed = false;

  bool placeholders = false;

  RawGeometry? geometry;

  XmlPiece? piece;

  final Map<String, String> attributes = {};
}

final class RawPage {
  RawPage(
    this.name,
    this.modelAttributes, {
    this.attributes = const {},
    this.fileAttributes = const {},
  });

  final String? name;

  final Map<String, String> modelAttributes;

  final Map<String, String> attributes;

  final Map<String, String> fileAttributes;

  final List<RawCell> cells = [];
}
