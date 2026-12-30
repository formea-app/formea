library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

final Map<String, Object?> schematicLabelProps = Map.unmodifiable({
  ...IconShapeDef.iconLabelProps,
  K.fontSize: 11,
});

ShapeDef schematicSymbol({
  required String id,
  required String name,
  required List<String> keywords,
  required List<UnitDetail> art,
  List<SymbolTerminal> terminals = const [],
  Map<String, String> anchors = const {},
  Rect2? textRect,
  double labelHeight = SymbolShapeDef.symbolLabelHeight,
  double minWidth = 8,
  double minHeight = 8,
  Map<String, Object?>? initialProps,
}) {
  SymbolShapeDef make(double? width) => SymbolShapeDef(
    id: id,
    name: name,
    keywords: keywords,
    art: art,
    terminals: terminals,
    anchors: anchors,
    textRect: textRect,
    labelHeight: labelHeight,
    defaultWidth: width,
    minWidth: minWidth,
    minHeight: minHeight,
    initialProps:
        initialProps ??
        (textRect == null && labelHeight > 0 ? schematicLabelProps : null),
    isWired: true,
  );
  var symbol = make(null);
  if (symbol.hasText && textRect == null && symbol.defaultWidth < 40) {
    symbol = make(40);
  }
  return symbol;
}

String _n(double v) {
  final r = (v * 1000).round() / 1000;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

String arrowHeadSvg(
  double tipX,
  double tipY,
  double dx,
  double dy, {
  double length = 5,
  double half = 2.2,
}) {
  final d = math.sqrt(dx * dx + dy * dy);
  final ux = dx / d, uy = dy / d;
  final bx = tipX - ux * length, by = tipY - uy * length;
  return 'M${_n(tipX)} ${_n(tipY)} '
      'L${_n(bx - uy * half)} ${_n(by + ux * half)} '
      'L${_n(bx + uy * half)} ${_n(by - ux * half)} Z';
}

List<UnitDetail> arrowArt(
  double x0,
  double y0,
  double x1,
  double y1, {
  double length = 5,
  double half = 2.2,
}) {
  final dx = x1 - x0, dy = y1 - y0;
  final d = math.sqrt(dx * dx + dy * dy);
  final ex = x1 - dx / d * length * 0.8, ey = y1 - dy / d * length * 0.8;
  return [
    UnitDetail.stroke('M${_n(x0)} ${_n(y0)} L${_n(ex)} ${_n(ey)}'),
    UnitDetail.solid(arrowHeadSvg(x1, y1, dx, dy, length: length, half: half)),
  ];
}
