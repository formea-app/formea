library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

@immutable
final class BoardViewTheme {
  const BoardViewTheme({
    this.accent = const ui.Color(0xFF2F6FED),
    this.guide = const ui.Color(0xFFE5398D),
    this.handleFill = const ui.Color(0xFFFFFFFF),
    this.handleBorder = const ui.Color(0xFF2F6FED),
    this.canvas = const ui.Color(0xFFFFFFFF),
    this.grid = const ui.Color(0x26000000),
    this.gridMajor = const ui.Color(0x40000000),
    this.textSelection = const ui.Color(0x552F6FED),
    this.desk = lightDesk,
    this.sheetShadow = const ui.Color(0x38000000),
    this.deskInk = const ui.Color(0x6B000000),
  });

  static const BoardViewTheme standard = BoardViewTheme();

  static const BoardViewTheme standardDark = BoardViewTheme(
    desk: darkDesk,
    sheetShadow: ui.Color(0x8C000000),
    deskInk: ui.Color(0x8CFFFFFF),
  );

  static const ui.Color lightDesk = ui.Color(0xFFE6E7EA);

  static const ui.Color darkDesk = ui.Color(0xFF1C1E22);

  final ui.Color accent;

  final ui.Color guide;

  final ui.Color handleFill;

  final ui.Color handleBorder;

  final ui.Color canvas;

  final ui.Color grid;

  final ui.Color gridMajor;

  final ui.Color textSelection;

  final ui.Color desk;

  final ui.Color sheetShadow;

  final ui.Color deskInk;

  BoardViewTheme copyWith({
    ui.Color? accent,
    ui.Color? guide,
    ui.Color? handleFill,
    ui.Color? handleBorder,
    ui.Color? canvas,
    ui.Color? grid,
    ui.Color? gridMajor,
    ui.Color? textSelection,
    ui.Color? desk,
    ui.Color? sheetShadow,
    ui.Color? deskInk,
  }) => BoardViewTheme(
    accent: accent ?? this.accent,
    guide: guide ?? this.guide,
    handleFill: handleFill ?? this.handleFill,
    handleBorder: handleBorder ?? this.handleBorder,
    canvas: canvas ?? this.canvas,
    grid: grid ?? this.grid,
    gridMajor: gridMajor ?? this.gridMajor,
    textSelection: textSelection ?? this.textSelection,
    desk: desk ?? this.desk,
    sheetShadow: sheetShadow ?? this.sheetShadow,
    deskInk: deskInk ?? this.deskInk,
  );

  @override
  bool operator ==(Object other) =>
      other is BoardViewTheme &&
      other.accent == accent &&
      other.guide == guide &&
      other.handleFill == handleFill &&
      other.handleBorder == handleBorder &&
      other.canvas == canvas &&
      other.grid == grid &&
      other.gridMajor == gridMajor &&
      other.textSelection == textSelection &&
      other.desk == desk &&
      other.sheetShadow == sheetShadow &&
      other.deskInk == deskInk;

  @override
  int get hashCode => Object.hash(
    accent,
    guide,
    handleFill,
    handleBorder,
    canvas,
    grid,
    gridMajor,
    textSelection,
    desk,
    sheetShadow,
    deskInk,
  );
}
