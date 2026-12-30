library;

import 'package:board_core/board_core.dart';

import 'eraser_choice.dart';
import 'ink_memory.dart';

final class EditorSettings {
  const EditorSettings({
    this.showGrid = true,
    this.snapToGrid = false,
    this.centerGuides = true,
    this.edgeGuides = true,
    this.spacingGuides = true,
    this.sizeGuides = true,
    this.connectorMode = true,
    this.penOnlyDrawing = true,
    this.fingerDraws = true,
    this.restHand = false,
    this.ink = const InkMemory(),
    this.eraser = const EraserChoice(),
    this.drawAndHold = true,
    this.scribbleErases = true,
    this.zoomLocked = false,
    this.writingBox = false,
    this.defaultRoute,
    this.handleSizePx = 10,
  });

  final bool showGrid;

  final bool snapToGrid;

  final bool centerGuides;

  final bool edgeGuides;

  final bool spacingGuides;

  final bool sizeGuides;

  final bool connectorMode;

  final bool penOnlyDrawing;

  final bool fingerDraws;

  final bool restHand;

  final InkMemory ink;

  final EraserChoice eraser;

  final bool drawAndHold;

  final bool scribbleErases;

  final bool zoomLocked;

  final bool writingBox;

  final RouteKind? defaultRoute;

  final double handleSizePx;

  bool get anyGuides =>
      centerGuides || edgeGuides || spacingGuides || sizeGuides;

  EditorSettings copyWith({
    bool? showGrid,
    bool? snapToGrid,
    bool? centerGuides,
    bool? edgeGuides,
    bool? spacingGuides,
    bool? sizeGuides,
    bool? connectorMode,
    bool? penOnlyDrawing,
    bool? fingerDraws,
    bool? restHand,
    InkMemory? ink,
    EraserChoice? eraser,
    bool? drawAndHold,
    bool? scribbleErases,
    bool? zoomLocked,
    bool? writingBox,
    RouteKind? defaultRoute,
    bool clearDefaultRoute = false,
    double? handleSizePx,
  }) => EditorSettings(
    showGrid: showGrid ?? this.showGrid,
    snapToGrid: snapToGrid ?? this.snapToGrid,
    centerGuides: centerGuides ?? this.centerGuides,
    edgeGuides: edgeGuides ?? this.edgeGuides,
    spacingGuides: spacingGuides ?? this.spacingGuides,
    sizeGuides: sizeGuides ?? this.sizeGuides,
    connectorMode: connectorMode ?? this.connectorMode,
    penOnlyDrawing: penOnlyDrawing ?? this.penOnlyDrawing,
    fingerDraws: fingerDraws ?? this.fingerDraws,
    restHand: restHand ?? this.restHand,
    ink: ink ?? this.ink,
    eraser: eraser ?? this.eraser,
    drawAndHold: drawAndHold ?? this.drawAndHold,
    scribbleErases: scribbleErases ?? this.scribbleErases,
    zoomLocked: zoomLocked ?? this.zoomLocked,
    writingBox: writingBox ?? this.writingBox,
    defaultRoute: clearDefaultRoute
        ? null
        : (defaultRoute ?? this.defaultRoute),
    handleSizePx: handleSizePx ?? this.handleSizePx,
  );

  @override
  bool operator ==(Object other) =>
      other is EditorSettings &&
      other.showGrid == showGrid &&
      other.snapToGrid == snapToGrid &&
      other.centerGuides == centerGuides &&
      other.edgeGuides == edgeGuides &&
      other.spacingGuides == spacingGuides &&
      other.sizeGuides == sizeGuides &&
      other.connectorMode == connectorMode &&
      other.penOnlyDrawing == penOnlyDrawing &&
      other.fingerDraws == fingerDraws &&
      other.restHand == restHand &&
      other.ink == ink &&
      other.eraser == eraser &&
      other.drawAndHold == drawAndHold &&
      other.scribbleErases == scribbleErases &&
      other.zoomLocked == zoomLocked &&
      other.writingBox == writingBox &&
      other.defaultRoute == defaultRoute &&
      other.handleSizePx == handleSizePx;

  @override
  int get hashCode => Object.hash(
    showGrid,
    snapToGrid,
    centerGuides,
    edgeGuides,
    spacingGuides,
    sizeGuides,
    connectorMode,
    penOnlyDrawing,
    fingerDraws,
    restHand,
    ink,
    eraser,
    drawAndHold,
    scribbleErases,
    zoomLocked,
    writingBox,
    defaultRoute,
    handleSizePx,
  );
}
