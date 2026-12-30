library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_interpreter.dart';
import 'package:board_io/src/outside/outside_plan.dart';
import 'package:board_shapes/board_shapes.dart';

const OutsideOptions roomy = OutsideOptions(
  viewportWidth: 100000,
  viewportHeight: 100000,
);

final OutsideInterpreter interpreter = OutsideInterpreter(
  shapes: StandardShapes.registry(),
);

OutsidePlan interpret(OutsideContent content, [OutsideOptions? options]) =>
    interpreter.interpret(content, options ?? roomy);

OutsidePlan interpretForms(
  Map<String, Uint8List> forms, {
  String? fileName,
  OutsideOptions? options,
}) => interpret(
  OutsideContent(
    items: [OutsideItem(forms: forms, fileName: fileName)],
  ),
  options,
);

Uint8List utf8Bytes(String text) => Uint8List.fromList(utf8.encode(text));

Uint8List _bytes(List<int> b) => Uint8List.fromList(b);

List<int> _u32be(int v) => [
  v >> 24 & 255,
  v >> 16 & 255,
  v >> 8 & 255,
  v & 255,
];
List<int> _u16be(int v) => [v >> 8 & 255, v & 255];
List<int> _u16le(int v) => [v & 255, v >> 8 & 255];
List<int> _u32le(int v) => [
  v & 255,
  v >> 8 & 255,
  v >> 16 & 255,
  v >> 24 & 255,
];

List<int> pngChunk(String type, List<int> data) {
  final typed = [...ascii.encode(type), ...data];
  return [..._u32be(data.length), ...typed, ..._u32be(getCrc32(typed))];
}

Uint8List png(
  int width,
  int height, {
  double? dpi,
  int? ppm,
  int unit = 1,
  List<List<int>> extra = const [],
}) {
  final perMetre = ppm ?? (dpi == null ? null : (dpi / 0.0254).round());
  return _bytes([
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    ...pngChunk('IHDR', [..._u32be(width), ..._u32be(height), 8, 6, 0, 0, 0]),
    if (perMetre != null)
      ...pngChunk('pHYs', [..._u32be(perMetre), ..._u32be(perMetre), unit]),
    for (final chunk in extra) ...chunk,
    ...pngChunk('IDAT', [0x78, 0x9C, 0x03, 0x00, 0x00, 0x00, 0x00, 0x01]),
    ...pngChunk('IEND', const []),
  ]);
}

List<int> jpegSegment(int marker, List<int> data) => [
  0xFF,
  marker,
  ..._u16be(data.length + 2),
  ...data,
];

List<int> jfif({int unit = 1, int x = 72, int y = 72}) => jpegSegment(0xE0, [
  ...ascii.encode('JFIF'),
  0,
  1,
  2,
  unit,
  ..._u16be(x),
  ..._u16be(y),
  0,
  0,
]);

List<int> exif({
  required bool bigEndian,
  int? orientation,
  int? dpi,
  int unit = 2,
}) {
  List<int> u16(int v) => bigEndian ? _u16be(v) : _u16le(v);
  List<int> u32(int v) => bigEndian ? _u32be(v) : _u32le(v);
  final entries = <List<int>>[
    if (orientation != null)
      [...u16(0x0112), ...u16(3), ...u32(1), ...u16(orientation), 0, 0],
    if (dpi != null) ...[
      [...u16(0x011A), ...u16(5), ...u32(1), ...u32(0)],
      [...u16(0x011B), ...u16(5), ...u32(1), ...u32(0)],
      [...u16(0x0128), ...u16(3), ...u32(1), ...u16(unit), 0, 0],
    ],
  ];
  final rationalAt = 8 + 2 + 12 * entries.length + 4;
  if (dpi != null) {
    final xi = orientation != null ? 1 : 0;
    entries[xi] = [...entries[xi].sublist(0, 8), ...u32(rationalAt)];
    entries[xi + 1] = [
      ...entries[xi + 1].sublist(0, 8),
      ...u32(rationalAt + 8),
    ];
  }
  final tiff = [
    ...(bigEndian ? ascii.encode('MM') : ascii.encode('II')),
    ...u16(42),
    ...u32(8),
    ...u16(entries.length),
    for (final e in entries) ...e,
    ...u32(0),
    if (dpi != null) ...[...u32(dpi), ...u32(1), ...u32(dpi), ...u32(1)],
  ];
  return jpegSegment(0xE1, [...ascii.encode('Exif'), 0, 0, ...tiff]);
}

Uint8List jpeg(
  int width,
  int height, {
  List<List<int>> segments = const [],
  int sof = 0xC0,
}) => _bytes([
  0xFF,
  0xD8,
  for (final s in segments) ...s,
  ...jpegSegment(sof, [8, ..._u16be(height), ..._u16be(width), 1, 1, 0x11, 0]),
  ...jpegSegment(0xDA, [1, 1, 0, 0, 63, 0]),
  0x00,
  0xFF,
  0xD9,
]);

Uint8List gif(int width, int height, {String version = '89a'}) => _bytes([
  ...ascii.encode('GIF$version'),
  ..._u16le(width),
  ..._u16le(height),
  0,
  0,
  0,
  0x3B,
]);

List<int> _riff(String chunk, List<int> data) => [
  ...ascii.encode('RIFF'),
  ..._u32le(4 + 8 + data.length),
  ...ascii.encode('WEBP'),
  ...ascii.encode(chunk),
  ..._u32le(data.length),
  ...data,
];

Uint8List webpLossy(int width, int height) => _bytes(
  _riff('VP8 ', [
    0,
    0,
    0,
    0x9D,
    0x01,
    0x2A,
    ..._u16le(width),
    ..._u16le(height),
    0,
    0,
  ]),
);

Uint8List webpLossless(int width, int height) {
  final bits = (width - 1) | (height - 1) << 14;
  return _bytes(_riff('VP8L', [0x2F, ..._u32le(bits), 0]));
}

Uint8List webpExtended(int width, int height) => _bytes(
  _riff('VP8X', [
    0,
    0,
    0,
    0,
    (width - 1) & 255,
    (width - 1) >> 8 & 255,
    (width - 1) >> 16 & 255,
    (height - 1) & 255,
    (height - 1) >> 8 & 255,
    (height - 1) >> 16 & 255,
  ]),
);

Uint8List bmp() => _bytes([
  ...ascii.encode('BM'),
  ..._u32le(70),
  0,
  0,
  0,
  0,
  ..._u32le(54),
  ..._u32le(40),
  ..._u32le(2),
  ..._u32le(2),
  1,
  0,
  24,
  0,
  ...List<int>.filled(24, 0),
]);

Uint8List tiff() => _bytes([0x49, 0x49, 0x2A, 0x00, ..._u32le(8), 0, 0]);

Uint8List ftyp(String major, List<String> compatible) {
  final body = [
    ...ascii.encode(major),
    ..._u32be(0),
    for (final b in compatible) ...ascii.encode(b),
  ];
  return _bytes([..._u32be(8 + body.length), ...ascii.encode('ftyp'), ...body]);
}

({OutsideContent content}) fixture(String name) {
  final json =
      jsonDecode(File('test/outside/fixtures/$name.json').readAsStringSync())
          as Map<String, Object?>;
  final items = [
    for (final raw in json['items']! as List<Object?>)
      _fixtureItem(raw! as Map<String, Object?>),
  ];
  return (
    content: OutsideContent(
      items: items,
      origin: json['origin'] == 'drop'
          ? OutsideOrigin.drop
          : OutsideOrigin.clipboard,
    ),
  );
}

OutsideItem _fixtureItem(Map<String, Object?> json) {
  final forms = <String, Uint8List>{};
  for (final MapEntry(:key, :value)
      in (json['forms']! as Map<String, Object?>).entries) {
    final spec = value! as Map<String, Object?>;
    forms[key] = switch (spec) {
      {'text': final String t} => utf8Bytes(t),
      {'base64': final String b} => base64.decode(b),
      {'png': final List<Object?> p} => png(
        p[0]! as int,
        p[1]! as int,
        dpi: p.length > 2 ? (p[2]! as num).toDouble() : null,
      ),
      _ => throw FormatException('bad form spec', spec),
    };
  }
  return OutsideItem(forms: forms, fileName: json['fileName'] as String?);
}

List<Node> nodesOf(OutsidePlan plan) => [
  for (final n in plan.nodes) Node.fromJson(n),
];

bool allFinite(Object? value) => switch (value) {
  final num n => n.isFinite,
  final List<Object?> l => l.every(allFinite),
  final Map<Object?, Object?> m => m.values.every(allFinite),
  _ => true,
};
