library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import 'ui_kit.dart';

final ShapeDef uiButton = CustomShapeDef(
  id: 'ui.button',
  name: 'Button',
  keywords: const ['button', 'action', 'cta', 'submit', 'control'],
  defaultWidth: 110,
  defaultHeight: 36,
  builder: uiBox,
);

final ShapeDef uiTextField = CustomShapeDef(
  id: 'ui.textField',
  name: 'Text field',
  keywords: const ['text', 'field', 'input', 'textbox', 'form', 'entry'],
  defaultWidth: 220,
  defaultHeight: 36,
  styleRole: StyleRole.outline,
  initialProps: uiLeftText,
  builder: (c) => uiBox(
    c,
    radius: 4,
    textBox: uiRect(minOf(10, c.w / 2), 0, c.w - minOf(10, c.w / 2), c.h),
  ),
);

final ShapeDef uiDropdown = CustomShapeDef(
  id: 'ui.dropdown',
  name: 'Dropdown',
  keywords: const ['dropdown', 'select', 'picker', 'combo', 'menu', 'list'],
  defaultWidth: 220,
  defaultHeight: 36,
  styleRole: StyleRole.outline,
  initialProps: uiLeftText,
  builder: (c) {
    final w = c.w, h = c.h, k = uiScale(c, 36);
    return uiBox(
      c,
      radius: 4,
      details: [
        uiStroke(uiChevron(w - 18 * k, h / 2, 5 * k, ChevronDirection.down)),
      ],
      textBox: uiRect(minOf(10, w / 2), 0, w - 34 * k, h),
    );
  },
);

ShapeDef _labelled(
  String id,
  String name,
  List<String> keywords,
  double markW,
  List<ShapeDetail> Function(Rect2 mark, double k) mark,
) => CustomShapeDef(
  id: id,
  name: name,
  keywords: keywords,
  defaultWidth: 150,
  defaultHeight: 28,
  styleRole: StyleRole.outline,
  initialProps: uiLeftText,
  builder: (c) {
    final h = c.h, k = uiScale(c, 28);
    final mh = 16 * k, mw = markW * k;
    final m = uiRect(2 * k, h / 2 - mh / 2, 2 * k + mw, h / 2 + mh / 2);
    return uiBox(
      c,
      radius: 0,
      details: mark(m, k),
      textBox: uiRect(minOf(m.right + 8 * k, c.w), 0, c.w, h),
      outlinePaint: OutlinePaint.none,
    );
  },
);

final ShapeDef uiCheckbox = _labelled(
  'ui.checkbox',
  'Checkbox',
  const ['checkbox', 'check', 'tick', 'option', 'toggle', 'form'],
  16,
  (m, k) => [
    uiBody(PathData.roundedRect(m, 3 * k)),
    uiStroke(
      PathData.build((b) {
        b.moveTo(m.left + 3.5 * k, m.top + 8.5 * k);
        b.lineTo(m.left + 6.8 * k, m.top + 11.8 * k);
        b.lineTo(m.left + 12.5 * k, m.top + 4.5 * k);
      }),
    ),
  ],
);

final ShapeDef uiRadio = _labelled(
  'ui.radio',
  'Radio button',
  const ['radio', 'option', 'choice', 'select', 'form'],
  16,
  (m, k) => [
    uiBody(PathData.ellipse(m)),
    uiSolid(uiCircle(m.center.x, m.center.y, 4 * k)),
  ],
);

final ShapeDef uiToggle = _labelled(
  'ui.toggle',
  'Switch',
  const ['toggle', 'switch', 'on', 'off', 'setting'],
  30,
  (m, k) => [
    uiBody(PathData.roundedRect(m, m.height / 2)),
    uiSolid(uiCircle(m.right - m.height / 2, m.center.y, 5 * k)),
  ],
);

final ShapeParam uiSliderValue = widthFractionParam(
  key: 'value',
  defaultValue: 0.4,
  atY: 0.5,
);

final ShapeDef uiSlider = CustomShapeDef(
  id: 'ui.slider',
  name: 'Slider',
  keywords: const ['slider', 'range', 'volume', 'track', 'value'],
  defaultWidth: 220,
  defaultHeight: 24,
  hasText: false,
  styleRole: StyleRole.outline,
  params: [uiSliderValue],
  builder: (c) {
    final w = c.w, h = c.h, k = uiScale(c, 24);
    final r = 8 * k, cy = h / 2;
    final x = clampTo(paramOf(c, uiSliderValue) * w, r, w - r);
    return uiBox(
      c,
      radius: 0,
      details: [
        uiStroke(uiLine(x + r, cy, w, cy)),
        uiSolid(
          PathData.roundedRect(uiRect(0, cy - 2 * k, x, cy + 2 * k), 2 * k),
        ),
        uiBody(uiCircle(x, cy, r)),
      ],
      outlinePaint: OutlinePaint.none,
    );
  },
);

final ShapeDef uiImage = CustomShapeDef(
  id: 'ui.image',
  name: 'Image',
  keywords: const ['image', 'picture', 'photo', 'placeholder', 'media'],
  defaultWidth: 160,
  defaultHeight: 120,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: (c) => uiBox(
    c,
    radius: 4,
    details: [
      uiStroke(
        PathData.build((b) {
          b.moveTo(0, 0);
          b.lineTo(c.w, c.h);
          b.moveTo(c.w, 0);
          b.lineTo(0, c.h);
        }),
      ),
    ],
  ),
);

final ShapeDef uiIcon = CustomShapeDef(
  id: 'ui.icon',
  name: 'Icon',
  keywords: const ['icon', 'glyph', 'symbol', 'placeholder'],
  defaultWidth: 32,
  defaultHeight: 32,
  lockAspect: true,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: (c) => uiBox(
    c,
    radius: c.minSide * 0.22,
    details: [
      uiStroke(
        PathData.ellipse(
          Rect2.fromLTRB(c.w * 0.3, c.h * 0.3, c.w * 0.7, c.h * 0.7),
        ),
      ),
    ],
  ),
);

final ShapeDef uiNavBar = CustomShapeDef(
  id: 'ui.navBar',
  name: 'Navigation bar',
  keywords: const ['navigation', 'nav', 'bar', 'header', 'toolbar', 'title'],
  defaultWidth: 360,
  defaultHeight: 52,
  styleRole: StyleRole.outline,
  builder: (c) {
    final w = c.w, h = c.h, k = uiScale(c, 52);
    final cy = h / 2, x = w - 20 * k;
    return uiBox(
      c,
      radius: 0,
      details: [
        uiStroke(uiChevron(18 * k, cy, 7 * k, ChevronDirection.left)),
        uiStroke(
          PathData.build((b) {
            for (final dy in [-6.0, 0.0, 6.0]) {
              b.moveTo(x - 8 * k, cy + dy * k);
              b.lineTo(x + 8 * k, cy + dy * k);
            }
          }),
        ),
      ],
      textBox: uiRect(40 * k, 0, w - 40 * k, h),
    );
  },
);

final ShapeDef uiTabBar = CustomShapeDef(
  id: 'ui.tabBar',
  name: 'Tab bar',
  keywords: const ['tab', 'tabs', 'bar', 'bottom', 'navigation', 'menu'],
  defaultWidth: 360,
  defaultHeight: 60,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: (c) {
    final w = c.w, h = c.h, k = uiScale(c, 60);
    final details = <ShapeDetail>[];
    for (var i = 0; i < 4; i++) {
      final cx = w * (2 * i + 1) / 8;
      final icon = uiRect(
        cx - 10 * k,
        h / 2 - 16 * k,
        cx + 10 * k,
        h / 2 + 4 * k,
      );
      final path = PathData.roundedRect(icon, 5 * k);
      details
        ..add(i == 0 ? uiSolid(path) : uiStroke(path))
        ..add(
          uiStroke(
            uiLine(cx - 12 * k, h / 2 + 13 * k, cx + 12 * k, h / 2 + 13 * k),
          ),
        );
    }
    return uiBox(c, radius: 0, details: details);
  },
);

final ShapeDef uiListItem = CustomShapeDef(
  id: 'ui.listItem',
  name: 'List item',
  keywords: const ['list', 'item', 'row', 'cell', 'entry', 'table'],
  defaultWidth: 360,
  defaultHeight: 56,
  styleRole: StyleRole.outline,
  initialProps: uiLeftText,
  builder: (c) {
    final w = c.w, h = c.h, k = uiScale(c, 56);
    final cy = h / 2;
    return uiBox(
      c,
      radius: 0,
      details: [
        uiBody(uiCircle(28 * k, cy, 16 * k)),
        uiStroke(uiChevron(w - 18 * k, cy, 6 * k, ChevronDirection.right)),
        uiStroke(uiLine(56 * k, h, w, h)),
      ],
      textBox: uiRect(56 * k, 0, w - 34 * k, h),
      outlinePaint: OutlinePaint.none,
    );
  },
);
