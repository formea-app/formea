library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

enum VideoHandKind { hand, tool, none }

enum VideoTool { pen, marker, chalk, pencil }

final class VideoHandStyle {
  const VideoHandStyle({
    this.kind = VideoHandKind.hand,
    this.tool = VideoTool.pen,
    this.skin = defaultSkin,
    this.sleeve = defaultSleeve,
    this.leftHanded = false,
  });

  static const VideoHandStyle none = VideoHandStyle(kind: VideoHandKind.none);

  static const int skinCount = 5;

  static const int sleeveCount = 6;

  static const int defaultSkin = 1;

  static const int defaultSleeve = 0;

  final VideoHandKind kind;

  final VideoTool tool;

  final int skin;

  final int sleeve;

  final bool leftHanded;

  VideoHandStyle copyWith({
    VideoHandKind? kind,
    VideoTool? tool,
    int? skin,
    int? sleeve,
    bool? leftHanded,
  }) => VideoHandStyle(
    kind: kind ?? this.kind,
    tool: tool ?? this.tool,
    skin: skin ?? this.skin,
    sleeve: sleeve ?? this.sleeve,
    leftHanded: leftHanded ?? this.leftHanded,
  );

  @override
  bool operator ==(Object other) =>
      other is VideoHandStyle &&
      other.kind == kind &&
      other.tool == tool &&
      other.skin == skin &&
      other.sleeve == sleeve &&
      other.leftHanded == leftHanded;

  @override
  int get hashCode => Object.hash(kind, tool, skin, sleeve, leftHanded);

  @override
  String toString() =>
      'VideoHandStyle(${kind.name}, ${tool.name}, skin $skin, '
      'sleeve $sleeve${leftHanded ? ', left' : ''})';
}

ui.Color videoSkinColor(int index) => _skins[index % _skins.length].base;

ui.Color? videoSleeveColor(int index) => _sleeves[index % _sleeves.length];

const double videoPenAngle = 48 * math.pi / 180;

const double videoHandSize = 0.19;

final class _Skin {
  const _Skin(this.base, this.shade, this.line, this.nail);

  final ui.Color base, shade, line, nail;
}

const _skins = [
  _Skin(
    ui.Color(0xFFF7D7BE),
    ui.Color(0xFFEBC1A3),
    ui.Color(0xFFC9966F),
    ui.Color(0xFFFBE7DA),
  ),
  _Skin(
    ui.Color(0xFFF2C79B),
    ui.Color(0xFFE0AE7E),
    ui.Color(0xFFB5805A),
    ui.Color(0xFFF8DCC4),
  ),
  _Skin(
    ui.Color(0xFFD9A273),
    ui.Color(0xFFC48A5A),
    ui.Color(0xFF9C6A40),
    ui.Color(0xFFEBC3A1),
  ),
  _Skin(
    ui.Color(0xFFA8703F),
    ui.Color(0xFF925C31),
    ui.Color(0xFF6E4322),
    ui.Color(0xFFC99A73),
  ),
  _Skin(
    ui.Color(0xFF6F4628),
    ui.Color(0xFF5C3820),
    ui.Color(0xFF3F2513),
    ui.Color(0xFF9A6C4B),
  ),
];

const List<ui.Color?> _sleeves = [
  ui.Color(0xFF55636B),
  ui.Color(0xFF2F4A73),
  ui.Color(0xFFB5483C),
  ui.Color(0xFF3F7D5A),
  ui.Color(0xFFECE6DA),
  null,
];

const _edge = ui.Color(0x38000000);

void paintVideoHand(
  ui.Canvas canvas,
  ui.Offset tip,
  VideoHandStyle style, {
  required double size,
  bool shadow = true,
}) {
  if (style.kind == VideoHandKind.none || !(size > 0)) return;
  final hand = style.kind == VideoHandKind.hand;
  final skin = _skins[style.skin % _skins.length];
  canvas
    ..save()
    ..translate(tip.dx, tip.dy);
  if (style.leftHanded) canvas.scale(-1, 1);
  canvas
    ..rotate(-videoPenAngle)
    ..scale(size);
  if (shadow) _paintShadow(canvas, style.tool, hand);
  if (hand) {
    _paintForearm(canvas, skin, _sleeves[style.sleeve % _sleeves.length]);
    _skinPart(canvas, _oval(0.37, 0.41, 0.2, 0.15), skin.shade, skin);
    _skinPart(canvas, _oval(0.44, 0.54, 0.19, 0.14), skin.shade, skin);
    _skinPart(canvas, _palm(), skin.base, skin);
    _skinPart(canvas, _capsule(0.5, 0.17, 0.165, 0.05, 0.04), skin.shade, skin);
  }
  _paintTool(canvas, style.tool);
  if (hand) {
    _skinPart(
      canvas,
      _capsule(0.6, -0.04, 0.215, -0.034, 0.044),
      skin.base,
      skin,
    );
    _skinPart(canvas, _capsule(0.52, 0.15, 0.2, 0.04, 0.045), skin.base, skin);
    _skinPart(canvas, _nail(0.176, -0.058, 0.062, 0.042), skin.nail, skin);
    canvas.drawPath(
      ui.Path()
        ..moveTo(0.62, 0.07)
        ..quadraticBezierTo(0.7, 0.13, 0.68, 0.22),
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 0.009
        ..strokeCap = ui.StrokeCap.round
        ..color = skin.line.withValues(alpha: 0.55),
    );
  }
  canvas.restore();
}

void _paintShadow(ui.Canvas canvas, VideoTool tool, bool hand) {
  final paint = ui.Paint()
    ..color = const ui.Color(0x26000000)
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 0.022);
  canvas
    ..save()
    ..translate(0.03, 0.04);
  canvas.drawPath(_toolOutline(tool), paint);
  if (hand) canvas.drawPath(_palm(), paint);
  canvas.restore();
}

void _paintForearm(ui.Canvas canvas, _Skin skin, ui.Color? sleeve) {
  const from = ui.Offset(0.62, 0.6), to = ui.Offset(0.52, 1.32);
  final arm = ui.Path()
    ..moveTo(0.44, 0.6)
    ..lineTo(0.82, 0.62)
    ..lineTo(0.76, 1.34)
    ..lineTo(0.3, 1.3)
    ..close();
  final color = sleeve ?? skin.base;
  ui.Shader fade(ui.Color c) => ui.Gradient.linear(
    from,
    to,
    [c, c, c.withValues(alpha: 0)],
    const [0, 0.45, 1],
  );
  canvas
    ..drawPath(arm, ui.Paint()..shader = fade(color))
    ..drawPath(
      arm,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 0.008
        ..strokeJoin = ui.StrokeJoin.round
        ..shader = fade(sleeve == null ? skin.line : _edge),
    );
  if (sleeve == null) return;
  final cuff = ui.Path()
    ..moveTo(0.43, 0.6)
    ..lineTo(0.83, 0.62)
    ..lineTo(0.822, 0.72)
    ..lineTo(0.415, 0.7)
    ..close();
  canvas
    ..drawPath(
      cuff,
      ui.Paint()
        ..color = ui.Color.lerp(sleeve, const ui.Color(0xFFFFFFFF), 0.2)!,
    )
    ..drawPath(
      cuff,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 0.008
        ..strokeJoin = ui.StrokeJoin.round
        ..color = _edge,
    );
}

ui.Path _palm() => ui.Path()
  ..moveTo(0.4, 0.06)
  ..cubicTo(0.46, -0.08, 0.66, -0.12, 0.76, -0.02)
  ..cubicTo(0.88, 0.1, 0.9, 0.42, 0.83, 0.66)
  ..lineTo(0.43, 0.64)
  ..cubicTo(0.4, 0.5, 0.33, 0.4, 0.33, 0.28)
  ..cubicTo(0.33, 0.18, 0.36, 0.12, 0.4, 0.06)
  ..close();

void _skinPart(ui.Canvas canvas, ui.Path path, ui.Color fill, _Skin skin) {
  canvas
    ..drawPath(path, ui.Paint()..color = fill)
    ..drawPath(
      path,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 0.008
        ..strokeJoin = ui.StrokeJoin.round
        ..color = skin.line,
    );
}

void _part(ui.Canvas canvas, ui.Path path, ui.Color fill) {
  canvas
    ..drawPath(path, ui.Paint()..color = fill)
    ..drawPath(
      path,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 0.007
        ..strokeJoin = ui.StrokeJoin.round
        ..color = _edge,
    );
}

(double, double) _toolSize(VideoTool tool) => switch (tool) {
  VideoTool.pen => (0.92, 0.032),
  VideoTool.marker => (0.86, 0.052),
  VideoTool.chalk => (0.4, 0.042),
  VideoTool.pencil => (0.97, 0.029),
};

ui.Path _toolOutline(VideoTool tool) {
  final (length, half) = _toolSize(tool);
  final nose = tool == VideoTool.chalk ? 0.0 : 0.12;
  return ui.Path()
    ..moveTo(0, 0)
    ..lineTo(nose, -half)
    ..lineTo(length, -half)
    ..lineTo(length, half)
    ..lineTo(nose, half)
    ..close();
}

void _paintTool(ui.Canvas canvas, VideoTool tool) {
  switch (tool) {
    case VideoTool.pen:
      _paintPen(canvas);
    case VideoTool.marker:
      _paintMarker(canvas);
    case VideoTool.chalk:
      _paintChalk(canvas);
    case VideoTool.pencil:
      _paintPencil(canvas);
  }
}

ui.Path _taper(double x0, double h0, double x1, double h1) => ui.Path()
  ..moveTo(x0, -h0)
  ..lineTo(x1, -h1)
  ..lineTo(x1, h1)
  ..lineTo(x0, h0)
  ..close();

ui.Path _bar(double x0, double x1, double h, {double r = 0}) =>
    ui.Path()..addRRect(
      ui.RRect.fromLTRBAndCorners(
        x0,
        -h,
        x1,
        h,
        topRight: ui.Radius.circular(r),
        bottomRight: ui.Radius.circular(r),
      ),
    );

void _paintPen(ui.Canvas canvas) {
  const h = 0.032;
  _part(canvas, _bar(0.11, 0.84, h), const ui.Color(0xFF3D5A80));
  canvas.drawRect(
    const ui.Rect.fromLTRB(0.11, -0.024, 0.84, -0.011),
    ui.Paint()..color = const ui.Color(0xFF5C7CA3),
  );
  _part(canvas, _bar(0.84, 0.92, h, r: h), const ui.Color(0xFFE07A5F));
  _part(canvas, _taper(0.035, 0.011, 0.11, h), const ui.Color(0xFFC9CED6));
  canvas.drawPath(
    _taper(0, 0, 0.035, 0.011),
    ui.Paint()..color = const ui.Color(0xFF2B2B2B),
  );
}

void _paintMarker(ui.Canvas canvas) {
  const h = 0.052;
  _part(canvas, _bar(0.15, 0.78, h), const ui.Color(0xFFF4F4F1));
  canvas.drawRect(
    const ui.Rect.fromLTRB(0.15, -0.04, 0.78, -0.022),
    ui.Paint()..color = const ui.Color(0xFFFFFFFF),
  );
  _part(canvas, _bar(0.52, 0.62, h), const ui.Color(0xFF2E3A46));
  _part(canvas, _bar(0.78, 0.86, h, r: 0.018), const ui.Color(0xFF2E3A46));
  _part(canvas, _taper(0.06, 0.03, 0.15, h), const ui.Color(0xFFB9C0C7));
  canvas.drawPath(
    ui.Path()
      ..moveTo(0.06, -0.024)
      ..lineTo(0.022, -0.024)
      ..quadraticBezierTo(-0.004, 0, 0.022, 0.024)
      ..lineTo(0.06, 0.024)
      ..close(),
    ui.Paint()..color = const ui.Color(0xFF22272B),
  );
}

void _paintChalk(ui.Canvas canvas) {
  const h = 0.042;
  final stick = ui.Path()
    ..addRRect(
      ui.RRect.fromLTRBR(-0.004, -h, 0.4, h, const ui.Radius.circular(0.012)),
    );
  _part(canvas, stick, const ui.Color(0xFFF5F2EA));
  canvas.drawRect(
    const ui.Rect.fromLTRB(0.01, 0.012, 0.39, 0.03),
    ui.Paint()..color = const ui.Color(0xFFE2DDD1),
  );
}

void _paintPencil(ui.Canvas canvas) {
  const h = 0.029;
  _part(canvas, _bar(0.13, 0.85, h), const ui.Color(0xFFF2B705));
  canvas.drawRect(
    const ui.Rect.fromLTRB(0.13, -0.01, 0.85, 0.01),
    ui.Paint()..color = const ui.Color(0xFFF7CF4A),
  );
  _part(canvas, _bar(0.85, 0.905, h), const ui.Color(0xFFB8BEC5));
  _part(canvas, _bar(0.905, 0.97, h, r: 0.016), const ui.Color(0xFFE79AA6));
  _part(canvas, _taper(0.032, 0.008, 0.13, h), const ui.Color(0xFFE3C39A));
  canvas.drawPath(
    _taper(0, 0, 0.032, 0.008),
    ui.Paint()..color = const ui.Color(0xFF3A3A3A),
  );
}

ui.Path _oval(double cx, double cy, double w, double h) => ui.Path()
  ..addOval(ui.Rect.fromCenter(center: ui.Offset(cx, cy), width: w, height: h));

ui.Path _nail(double x, double y, double w, double h) => ui.Path()
  ..addRRect(
    ui.RRect.fromLTRBR(x, y, x + w, y + h, const ui.Radius.circular(0.016)),
  );

ui.Path _capsule(double x0, double y0, double x1, double y1, double r) {
  final dx = x1 - x0, dy = y1 - y0;
  final length = math.sqrt(dx * dx + dy * dy);
  final angle = math.atan2(dy, dx);
  final bar = ui.Path()
    ..addRRect(
      ui.RRect.fromLTRBR(-r, -r, length + r, r, ui.Radius.circular(r)),
    );
  return bar.transform(_rotation(angle, x0, y0));
}

Float64List _rotation(double angle, double tx, double ty) {
  final c = math.cos(angle), s = math.sin(angle);
  return Float64List.fromList([
    c,
    s,
    0,
    0,
    -s,
    c,
    0,
    0,
    0,
    0,
    1,
    0,
    tx,
    ty,
    0,
    1,
  ]);
}
