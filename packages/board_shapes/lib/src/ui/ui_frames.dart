library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import 'ui_kit.dart';

final ShapeDef uiPhone = CustomShapeDef(
  id: 'ui.phone',
  name: 'Phone',
  keywords: const ['phone', 'mobile', 'screen', 'device', 'app', 'frame'],
  defaultWidth: 220,
  defaultHeight: 440,
  isContainer: true,
  styleRole: StyleRole.outline,
  initialProps: uiTopLeftText,
  builder: (c) {
    final w = c.w, h = c.h;
    final k = clampTo(c.minSide / 120, 0, 1);
    final inset = 8 * k;
    final screen = uiRect(inset, inset, w - inset, h - inset);
    final notch = uiRect(
      w / 2 - 26 * k,
      inset + 6 * k,
      w / 2 + 26 * k,
      inset + 13 * k,
    );
    return uiBox(
      c,
      radius: 28 * k,
      details: [
        uiStroke(PathData.roundedRect(screen, 21 * k)),
        uiSolid(PathData.roundedRect(notch, 3.5 * k)),
        uiStroke(
          uiLine(w / 2 - 28 * k, h - 16 * k, w / 2 + 28 * k, h - 16 * k),
        ),
      ],
      textBox: uiRect(
        inset + 8 * k,
        inset + 22 * k,
        w - inset - 8 * k,
        h - 24 * k,
      ),
    );
  },
);

final ShapeDef uiBrowser = CustomShapeDef(
  id: 'ui.browser',
  name: 'Browser window',
  keywords: const ['browser', 'web', 'window', 'page', 'website', 'desktop'],
  defaultWidth: 480,
  defaultHeight: 320,
  isContainer: true,
  styleRole: StyleRole.outline,
  initialProps: uiTopLeftText,
  builder: (c) {
    final w = c.w, h = c.h;
    final k = clampTo(c.minSide / 80, 0, 1);
    final bar = minOf(34 * k, h);
    final cy = bar / 2;
    final address = uiRect(64 * k, cy - 8 * k, w - 12 * k, cy + 8 * k);
    return uiBox(
      c,
      details: [
        uiStroke(uiLine(0, bar, w, bar)),
        for (final x in [14.0, 26.0, 38.0])
          uiStroke(uiCircle(x * k, cy, 3.5 * k)),
        uiStroke(PathData.roundedRect(address, 8 * k)),
      ],
      textBox: uiRect(10 * k, bar + 8 * k, w - 10 * k, h - 8 * k),
    );
  },
);

final ShapeDef uiCard = CustomShapeDef(
  id: 'ui.card',
  name: 'Card',
  keywords: const ['card', 'panel', 'tile', 'container', 'box', 'section'],
  defaultWidth: 240,
  defaultHeight: 160,
  isContainer: true,
  styleRole: StyleRole.outline,
  initialProps: uiTopLeftText,
  builder: (c) {
    final k = clampTo(c.minSide / 40, 0, 1);
    return uiBox(
      c,
      radius: 12,
      textBox: uiRect(12 * k, 10 * k, c.w - 12 * k, c.h - 10 * k),
    );
  },
);

final ShapeDef uiModal = CustomShapeDef(
  id: 'ui.modal',
  name: 'Modal dialog',
  keywords: const ['modal', 'dialog', 'popup', 'alert', 'overlay', 'window'],
  defaultWidth: 320,
  defaultHeight: 200,
  isContainer: true,
  styleRole: StyleRole.outline,
  initialProps: uiLeftText,
  builder: (c) {
    final w = c.w, h = c.h;
    final k = clampTo(c.minSide / 100, 0, 1);
    final head = minOf(44 * k, h);
    final x = w - 22 * k, y = head / 2, s = 5 * k;
    final button = uiRect(w - 88 * k, h - 42 * k, w - 14 * k, h - 14 * k);
    return uiBox(
      c,
      radius: 12,
      details: [
        uiStroke(uiLine(0, head, w, head)),
        uiStroke(
          PathData.build((b) {
            b.moveTo(x - s, y - s);
            b.lineTo(x + s, y + s);
            b.moveTo(x + s, y - s);
            b.lineTo(x - s, y + s);
          }),
        ),
        uiStroke(PathData.roundedRect(button, uiRadius * k)),
      ],
      textBox: uiRect(14 * k, 0, w - 40 * k, head),
    );
  },
);
