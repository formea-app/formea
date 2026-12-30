library;

import 'package:flutter/material.dart';

import '../dock/tool_dock.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';

@immutable
final class CanvasChromeGeometry {
  factory CanvasChromeGeometry.of(
    BuildContext context, {
    required bool compact,
    required double height,
  }) {
    final safe = MediaQuery.paddingOf(context);
    final row = BoardDensity.of(context).minTarget;
    final tallest = dockTallestHeight(context);
    final controlsTop = safe.top + BoardSpace.s;
    final dockTop = controlsTop + row + BoardSpace.s;
    final panelTop = dockTop + tallest + BoardSpace.s;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final needed = compact
        ? dockTop + 3 * row + 4 * BoardSpace.s
        : panelTop + row + 3 * BoardSpace.s;
    final isTight = keyboard > 0 && height - keyboard < needed;
    return CanvasChromeGeometry._(
      safe: safe,
      row: row,
      controlsTop: controlsTop,
      dockTop: dockTop,
      panelTop: panelTop,
      barTop: compact || isTight
          ? controlsTop + row
          : dockTop + row + 2 * dockPadding,
      findTop: compact || isTight ? dockTop : panelTop,
      isTight: isTight,
      dockBottom: safe.bottom > 0 ? safe.bottom : edge,
      cornerBottom: edge + (compact ? 0 : safe.bottom),
      dockTallest: tallest,
    );
  }

  const CanvasChromeGeometry._({
    required this.safe,
    required this.row,
    required this.controlsTop,
    required this.dockTop,
    required this.panelTop,
    required this.barTop,
    required this.findTop,
    required this.isTight,
    required this.dockBottom,
    required this.cornerBottom,
    required this.dockTallest,
  });

  static const double edge = BoardSpace.m;

  final EdgeInsets safe;

  final double row;

  final double controlsTop;

  final double dockTop;

  final bool isTight;

  final double panelTop;

  final double dockBottom;

  final double cornerBottom;

  final double dockTallest;

  final double barTop;

  double barBottom({
    required bool compact,
    required bool onSheet,
    required bool tabs,
  }) => !compact
      ? cornerBottom + row
      : dockBottom +
            (onSheet ? dockTallest : row + 2 * dockPadding) +
            BoardSpace.s +
            (tabs ? row + BoardSpace.s : 0) +
            row;

  final double findTop;

  double get panelBottom => cornerBottom + row + BoardSpace.s;
}
