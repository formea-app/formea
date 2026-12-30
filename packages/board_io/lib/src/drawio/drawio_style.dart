library;

import 'package:board_core/board_core.dart';

final class DrawioStyle {
  DrawioStyle._(this.values, this.names)
    : _sheet = {for (final n in names) ...?_stylesheet[n]};

  factory DrawioStyle.parse(String style) {
    final values = <String, String>{};
    final names = <String>[];
    String? lastKey;
    for (final raw in style.split(';')) {
      final part = raw.trim();
      if (part.isEmpty) continue;
      final eq = part.indexOf('=');
      if (eq < 0) {
        if (lastKey == 'image' &&
            part.startsWith('base64,') &&
            values['image']!.startsWith('data:')) {
          values['image'] = '${values['image']};$part';
          continue;
        }
        names.add(part);
        lastKey = null;
      } else {
        lastKey = part.substring(0, eq).trim();
        values[lastKey] = part.substring(eq + 1).trim();
      }
    }
    return DrawioStyle._(values, names);
  }

  final Map<String, String> values;

  final List<String> names;

  final Map<String, String> _sheet;

  String? operator [](String key) => values[key] ?? _sheet[key];

  bool flag(String key, {bool fallback = false}) {
    final v = this[key];
    if (v == null) return fallback;
    return v == '1' || v == 'true';
  }

  double? number(String key) {
    final v = this[key];
    final d = v == null ? null : double.tryParse(v);
    return d != null && d.isFinite ? d : null;
  }

  DrawioStyle copyWith(Map<String, String> changed) =>
      DrawioStyle._({...values, ...changed}, names);

  bool hasName(String name) => names.contains(name);
}

const Map<String, Map<String, String>> _stylesheet = {
  'text': {
    'fillColor': 'none',
    'strokeColor': 'none',
    'align': 'left',
    'verticalAlign': 'top',
  },
  'edgeLabel': {
    'fillColor': 'none',
    'strokeColor': 'none',
    'align': 'left',
    'verticalAlign': 'top',
    'fontSize': '11',
  },
  'swimlane': {'fontStyle': '1', 'startSize': '23'},
  'group': {'fillColor': 'none', 'strokeColor': 'none', 'verticalAlign': 'top'},
  'line': {'strokeWidth': '4', 'verticalAlign': 'top'},
  'image': {'verticalAlign': 'top', 'verticalLabelPosition': 'bottom'},
  'label': {'fontStyle': '1', 'align': 'left', 'spacingLeft': '52'},
  'icon': {
    'fontStyle': '1',
    'verticalAlign': 'top',
    'verticalLabelPosition': 'bottom',
  },
  'gray': {'fillColor': '#F5F5F5', 'strokeColor': '#666666'},
  'blue': {'fillColor': '#DAE8FC', 'strokeColor': '#6C8EBF'},
  'green': {'fillColor': '#D5E8D4', 'strokeColor': '#82B366'},
  'turquoise': {'fillColor': '#D5E8D4', 'strokeColor': '#6A9153'},
  'yellow': {'fillColor': '#FFF2CC', 'strokeColor': '#D6B656'},
  'orange': {'fillColor': '#FFCD28', 'strokeColor': '#D79B00'},
  'red': {'fillColor': '#F8CECC', 'strokeColor': '#B85450'},
  'pink': {'fillColor': '#E6D0DE', 'strokeColor': '#996185'},
  'purple': {'fillColor': '#E1D5E7', 'strokeColor': '#9673A6'},
};

enum ColorKind { absent, none, defaultColor, value, invalid }

typedef ParsedColor = ({ColorKind kind, ColorValue? color});

ParsedColor parseDrawioColor(String? raw) {
  if (raw == null) return (kind: ColorKind.absent, color: null);
  var s = raw.trim().toLowerCase();
  if (s.isEmpty) return (kind: ColorKind.absent, color: null);
  if (s.startsWith('light-dark(') && s.endsWith(')')) {
    final inner = s.substring(11, s.length - 1);
    final comma = _topLevelComma(inner);
    s = (comma < 0 ? inner : inner.substring(0, comma)).trim();
  }
  if (s == 'none' || s == 'transparent') {
    return (kind: ColorKind.none, color: null);
  }
  if (s == 'default' || s == 'inherit') {
    return (kind: ColorKind.defaultColor, color: null);
  }
  final color = _hex(s) ?? _rgb(s) ?? _named[s];
  return color == null
      ? (kind: ColorKind.invalid, color: null)
      : (kind: ColorKind.value, color: color);
}

int _topLevelComma(String s) {
  var depth = 0;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (c == '(') depth++;
    if (c == ')') depth--;
    if (c == ',' && depth == 0) return i;
  }
  return -1;
}

ColorValue? _hex(String s) {
  if (!s.startsWith('#')) return null;
  final h = s.substring(1);
  if (!RegExp(r'^[0-9a-f]+$').hasMatch(h)) return null;
  switch (h.length) {
    case 3:
      final r = int.parse(h[0] * 2, radix: 16);
      final g = int.parse(h[1] * 2, radix: 16);
      final b = int.parse(h[2] * 2, radix: 16);
      return ColorValue.rgb(r, g, b);
    case 6:
      return ColorValue(0xFF000000 | int.parse(h, radix: 16));
    case 8:
      final v = int.parse(h, radix: 16);
      return ColorValue(((v & 0xFF) << 24) | (v >> 8));
    default:
      return null;
  }
}

ColorValue? _rgb(String s) {
  final m = RegExp(r'^rgba?\(([^)]*)\)$').firstMatch(s);
  if (m == null) return null;
  final parts = m.group(1)!.split(RegExp(r'[,\s/]+'))
    ..removeWhere((p) => p.isEmpty);
  if (parts.length < 3 || parts.length > 4) return null;
  int channel(String p) {
    final pct = p.endsWith('%');
    final v = double.tryParse(pct ? p.substring(0, p.length - 1) : p) ?? 0;
    return (pct ? v * 255 / 100 : v).round().clamp(0, 255);
  }

  final color = ColorValue.rgb(
    channel(parts[0]),
    channel(parts[1]),
    channel(parts[2]),
  );
  if (parts.length == 4) {
    final a = double.tryParse(parts[3].replaceAll('%', '')) ?? 1;
    return color.withOpacity(parts[3].endsWith('%') ? a / 100 : a);
  }
  return color;
}

const Map<String, ColorValue> _named = {
  'black': ColorValue.rgb(0, 0, 0),
  'white': ColorValue.rgb(255, 255, 255),
  'red': ColorValue.rgb(255, 0, 0),
  'green': ColorValue.rgb(0, 128, 0),
  'lime': ColorValue.rgb(0, 255, 0),
  'blue': ColorValue.rgb(0, 0, 255),
  'yellow': ColorValue.rgb(255, 255, 0),
  'orange': ColorValue.rgb(255, 165, 0),
  'purple': ColorValue.rgb(128, 0, 128),
  'gray': ColorValue.rgb(128, 128, 128),
  'grey': ColorValue.rgb(128, 128, 128),
  'silver': ColorValue.rgb(192, 192, 192),
  'maroon': ColorValue.rgb(128, 0, 0),
  'navy': ColorValue.rgb(0, 0, 128),
  'teal': ColorValue.rgb(0, 128, 128),
  'olive': ColorValue.rgb(128, 128, 0),
  'aqua': ColorValue.rgb(0, 255, 255),
  'cyan': ColorValue.rgb(0, 255, 255),
  'fuchsia': ColorValue.rgb(255, 0, 255),
  'magenta': ColorValue.rgb(255, 0, 255),
  'pink': ColorValue.rgb(255, 192, 203),
  'brown': ColorValue.rgb(165, 42, 42),
};
