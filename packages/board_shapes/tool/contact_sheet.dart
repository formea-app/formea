import 'dart:io';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';

const double _cellW = 190;
const double _cellH = 170;
const int _columns = 8;
const String _ink = '#1F2328';

void main(List<String> args) {
  final plain = args.contains('--plain');
  final wanted = args.where((a) => !a.startsWith('--')).toSet();
  final libraries = StandardShapes.libraries
      .where((l) => wanted.isEmpty || wanted.contains(l.id))
      .toList();

  final out = StringBuffer();
  var y = 0.0;
  final body = StringBuffer();
  for (final library in libraries) {
    body.writeln(
      '<text x="12" y="${y + 26}" font-size="18" font-weight="700" '
      'font-family="Helvetica, Arial, sans-serif" fill="$_ink">'
      '${library.name} (${library.id}) — ${library.shapes.length}</text>',
    );
    y += 40;
    for (var i = 0; i < library.shapes.length; i++) {
      final def = library.shapes[i];
      final cx = (i % _columns) * _cellW;
      final cy = y + (i ~/ _columns) * _cellH;
      body.write(_cell(def, cx, cy, plain));
    }
    y += ((library.shapes.length + _columns - 1) ~/ _columns) * _cellH + 16;
  }
  const width = _columns * _cellW;
  out
    ..writeln(
      '<svg xmlns="http://www.w3.org/2000/svg" width="$width" height="$y" '
      'viewBox="0 0 $width $y">',
    )
    ..writeln('<rect width="100%" height="100%" fill="#FFFFFF"/>')
    ..write(body)
    ..writeln('</svg>');
  stdout.write(out);
}

String _cell(ShapeDef def, double cx, double cy, bool plain) {
  const maxW = _cellW - 30;
  const maxH = _cellH - 50;
  var scale = 1.0;
  if (def.defaultWidth > maxW) scale = maxW / def.defaultWidth;
  if (def.defaultHeight * scale > maxH) scale = maxH / def.defaultHeight;
  final w = def.defaultWidth;
  final h = def.defaultHeight;
  final g = def.build(ShapeBuildContext(w, h, def.resolveParams(const {})));

  final initial = def.initialProps;
  var fill = switch (def.styleRole) {
    StyleRole.note => '#FFE066',
    StyleRole.solid => _ink,
    StyleRole.text ||
    StyleRole.container ||
    StyleRole.outline ||
    StyleRole.artwork => 'none',
    StyleRole.surface || StyleRole.icon => '#F4F6F8',
  };
  var stroke = switch (def.styleRole) {
    StyleRole.note || StyleRole.text => 'none',
    _ => _ink,
  };
  var textColor = _ink;
  if (initial['fill'] case final String f) fill = f;
  if (initial['stroke'] case final String s) stroke = s;
  if (initial['tColor'] case final String t) textColor = t;

  final tx = cx + (_cellW - w * scale) / 2;
  final ty = cy + 8 + (maxH - h * scale) / 2;
  final b = StringBuffer()
    ..writeln(
      '<g transform="translate(${_n(tx)} ${_n(ty)}) scale(${_n(scale)})" '
      'stroke-width="1.5" stroke-linejoin="round" stroke-linecap="round">',
    );

  final outline = g.outline.toSvg();
  switch (g.outlinePaint) {
    case OutlinePaint.fillAndStroke:
      b.writeln('<path d="$outline" fill="$fill" stroke="$stroke"/>');
    case OutlinePaint.strokeOnly:
      b.writeln('<path d="$outline" fill="none" stroke="$stroke"/>');
    case OutlinePaint.none:
      if (!plain) {
        b.writeln(
          '<path d="$outline" fill="none" stroke="#C8CDD3" '
          'stroke-width="0.5" stroke-dasharray="1 2"/>',
        );
      }
  }
  for (final d in g.details) {
    final path = d.path.toSvg();
    final attrs = switch (d.paint) {
      DetailPaint.stroke => 'fill="none" stroke="$stroke"',
      DetailPaint.fill => 'fill="$fill" stroke="none"',
      DetailPaint.fillAndStroke => 'fill="$fill" stroke="$stroke"',
      DetailPaint.strokeFill => 'fill="$stroke" stroke="none"',
      DetailPaint.textFill => 'fill="$textColor" stroke="none"',
      DetailPaint.art => 'fill="#888" stroke="none"',
    };
    b.writeln('<path d="$path" $attrs/>');
  }
  if (!plain) {
    final t = g.textBox;
    if (def.hasText) {
      b.writeln(
        '<rect x="${_n(t.left)}" y="${_n(t.top)}" width="${_n(t.width)}" '
        'height="${_n(t.height)}" fill="none" stroke="#E0457B" '
        'stroke-width="0.6" stroke-dasharray="3 2"/>',
      );
    }
    for (final p in g.ports) {
      b.writeln(
        '<circle cx="${_n(p.u * w)}" cy="${_n(p.v * h)}" r="2.2" '
        'fill="#0B8F8A" stroke="none"/>',
      );
    }
  }
  b
    ..writeln('</g>')
    ..writeln(
      '<text x="${_n(cx + _cellW / 2)}" y="${_n(cy + _cellH - 22)}" '
      'text-anchor="middle" font-size="11" '
      'font-family="Helvetica, Arial, sans-serif" fill="#57606A">'
      '${def.id}</text>',
    );
  return b.toString();
}

String _n(double v) => v.toStringAsFixed(2);
