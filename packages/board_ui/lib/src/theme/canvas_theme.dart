library;

import 'package:board_view/board_view.dart';
import 'package:flutter/widgets.dart';

import 'board_theme.dart';

const Color darkChromeDesk = Color(0xFF3A3B3F);

const Color darkChromeDeskInk = Color(0x99FFFFFF);

BoardViewTheme boardCanvasTheme(Brightness brightness) =>
    brightness == Brightness.dark
    ? BoardTheme.canvas.copyWith(
        desk: darkChromeDesk,
        deskInk: darkChromeDeskInk,
      )
    : BoardTheme.canvas;

BoardViewTheme boardCanvasThemeOf(BuildContext context) =>
    boardCanvasTheme(BoardTheme.of(context).brightness);
