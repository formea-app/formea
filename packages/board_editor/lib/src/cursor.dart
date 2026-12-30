library;

enum CursorKind {
  basic,

  click,

  move,

  grab,

  grabbing,

  crosshair,

  text,

  resizeUpDown,

  resizeLeftRight,

  resizeUpLeftDownRight,

  resizeUpRightDownLeft,

  rotate,

  pen,

  eraser,

  notAllowed,
}

CursorKind resizeCursorForAngle(double degrees) {
  var a = degrees % 180;
  if (a < 0) a += 180;
  final sector = ((a + 22.5) ~/ 45) % 4;
  return switch (sector) {
    0 => CursorKind.resizeLeftRight,
    1 => CursorKind.resizeUpLeftDownRight,
    2 => CursorKind.resizeUpDown,
    _ => CursorKind.resizeUpRightDownLeft,
  };
}
