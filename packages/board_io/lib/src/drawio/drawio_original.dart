library;

import 'dart:convert';

import 'package:board_core/board_core.dart';

import 'drawio_way.dart' show drawioNumber;

const String originalCellKey = 'drawio.cell';

const String originalPartKey = 'drawio.part';

const String originalPageKey = 'drawio.page';

bool isDrawioKey(String key) => key.startsWith('drawio.');

const String _pageLink = 'data:page/id,';

String? pageInLink(String link) => link.startsWith(_pageLink)
    ? link.substring(_pageLink.length).split(RegExp('[?&]')).first
    : null;

String linkToPage(String id) => '$_pageLink$id';

final class StyleText {
  StyleText._(this._parts);

  factory StyleText.parse(String style) {
    final parts = <(String, String?)>[];
    for (final raw in style.split(';')) {
      if (raw.trim().isEmpty) continue;
      final eq = raw.indexOf('=');
      if (raw.trimLeft().startsWith('base64,') &&
          parts.isNotEmpty &&
          (parts.last.$2?.startsWith('data:') ?? false)) {
        final (key, value) = parts.removeLast();
        parts.add((key, '$value;$raw'));
      } else if (eq < 0) {
        parts.add((raw.trim(), null));
      } else {
        parts.add((raw.substring(0, eq).trim(), raw.substring(eq + 1)));
      }
    }
    return StyleText._(parts);
  }

  final List<(String, String?)> _parts;

  String? operator [](String key) {
    for (final (k, v) in _parts.reversed) {
      if (k == key && v != null) return v;
    }
    return null;
  }

  void operator []=(String key, String value) {
    final at = _parts.lastIndexWhere((p) => p.$1 == key && p.$2 != null);
    if (at < 0) {
      _parts.add((key, value));
    } else {
      _parts[at] = (key, value);
    }
  }

  void replace(Set<String> keys, Map<String, String> pairs) {
    _parts.removeWhere(
      (p) => p.$2 != null && keys.contains(p.$1) && !pairs.containsKey(p.$1),
    );
    pairs.forEach((k, v) => this[k] = v);
  }

  @override
  String toString() =>
      [for (final (k, v) in _parts) v == null ? '$k;' : '$k=$v;'].join();
}

const String assetInStyle = '@';

const Map<String, List<String>> _sides = {
  'N': [K.name],
  'H': [K.hidden],
  'K': [K.locked],
  'U': [K.link],
  'S': [K.shape, K.params],
  'F': [K.fill],
  'L': [K.stroke, K.strokeW, K.dash],
  'O': [K.opacity],
  'D': [K.shadow],
  'T': [K.text],
  'E': [K.textStart, K.textEnd],
  'Y': [K.font, K.fontSize, K.tColor, K.bold, K.italic, K.underline, K.strike],
  'P': [K.tAlign, K.tVAlign, K.tPad],
  'I': [K.asset, K.crop],
  'R': [K.route, K.corner],
  'A': [K.startMarker],
  'B': [K.endMarker],
  'G': [K.bg],
  'Q': [K.grid, K.gridSize],
};

Map<String, String> digestsOf(Node n) => {
  for (final MapEntry(:key, value: props) in _sides.entries)
    if (props.any((p) => n.props[p] != null))
      key: digest([for (final p in props) n.props[p]]),
};

String wayDigest(
  ConnectorNode n,
  Vec2 origin,
  String Function(NodeId id) cellOf,
) {
  Object at(Vec2 p) => [_whole(p.x - origin.x), _whole(p.y - origin.y)];
  Object end(Endpoint e) => switch (e) {
    BoundEndpoint(:final node, :final anchor) => [
      cellOf(node),
      anchor.toJson(),
    ],
    FreeEndpoint(:final point) => at(point),
  };
  return digest([end(n.from), end(n.to), for (final p in n.points) at(p)]);
}

double _whole(double v) => (v * 100).roundToDouble();

String digest(Object? v) {
  var h = 0x811C9DC5;
  for (final unit in _canonical(v).codeUnits) {
    h ^= unit;
    h =
        ((h & 0xFFFF) * 0x01000193 +
            ((((h >> 16) & 0xFFFF) * 0x01000193 & 0xFFFF) << 16)) &
        0xFFFFFFFF;
  }
  return h.toRadixString(36);
}

String _canonical(Object? v) => switch (v) {
  final num n => drawioNumber(n.toDouble()),
  final List<Object?> l => '[${l.map(_canonical).join(',')}]',
  final Map<Object?, Object?> m =>
    '{${(m.keys.map((k) => '$k').toList()..sort()).map((k) => '$k:${_canonical(m[k])}').join(',')}}',
  _ => jsonEncode(v),
};

final class OriginalCell {
  const OriginalCell({
    required this.id,
    this.xml,
    this.box = const [],
    this.frame = const [0, 0],
    this.node = const [],
    this.digests = const {},
    this.way,
    this.merged = const [],
    this.through = const [],
    this.labelApart = false,
    this.pieces = 0,
  });

  final String id;

  final String? xml;

  final List<double> box;

  final List<double> frame;

  final List<double> node;

  final Map<String, String> digests;

  final String? way;

  final List<String> merged;

  final List<PassedCell> through;

  final bool labelApart;

  final int pieces;

  String encode() => jsonEncode({
    'i': id,
    'x': ?xml,
    if (box.isNotEmpty) 'b': _numbers(box),
    if (frame[0] != 0 || frame[1] != 0) 'f': _numbers(frame),
    if (node.isNotEmpty) 'n': _numbers(node),
    if (digests.isNotEmpty) 'd': digests,
    'w': ?way,
    if (merged.isNotEmpty) 'k': merged,
    if (through.isNotEmpty)
      't': [
        for (final t in through)
          [
            t.xml,
            jsonNum(t.x),
            jsonNum(t.y),
            (t.labelApart ? 1 : 0) | (t.held ? 2 : 0),
          ],
      ],
    if (labelApart) 'l': 1,
    if (pieces > 0) 'p': pieces,
  });

  static OriginalCell? of(Node n) {
    final json = _map(n.data[originalCellKey]);
    final id = json?['i'];
    if (json == null || id is! String) return null;
    return OriginalCell(
      id: id,
      xml: json['x'] is String ? json['x']! as String : null,
      box: _doubles(json['b']),
      frame: json['f'] == null ? const [0, 0] : _doubles(json['f'], 2),
      node: _doubles(json['n']),
      digests: _digests(json['d']),
      way: json['w'] is String ? json['w']! as String : null,
      merged: [
        if (json['k'] case final List<Object?> l) ...l.whereType<String>(),
      ],
      through: [
        if (json['t'] case final List<Object?> l)
          for (final e in l)
            if (e case [
              final String xml,
              final num x,
              final num y,
              final int a,
            ])
              (
                xml: xml,
                x: x.toDouble(),
                y: y.toDouble(),
                labelApart: a & 1 != 0,
                held: a & 2 != 0,
              ),
      ],
      labelApart: json['l'] == 1,
      pieces: json['p'] is int ? json['p']! as int : 0,
    );
  }
}

typedef PassedCell = ({
  String xml,
  double x,
  double y,
  bool labelApart,
  bool held,
});

final class OriginalPart {
  const OriginalPart({
    required this.cell,
    required this.isLabel,
    required this.node,
    required this.digests,
  });

  final String cell;

  final bool isLabel;

  final List<double> node;

  final Map<String, String> digests;

  String encode() => jsonEncode({
    'c': cell,
    if (isLabel) 'l': 1,
    'n': _numbers(node),
    'd': digests,
  });

  static OriginalPart? of(Node n) {
    final json = _map(n.data[originalPartKey]);
    final cell = json?['c'];
    if (json == null || cell is! String) return null;
    return OriginalPart(
      cell: cell,
      isLabel: json['l'] == 1,
      node: _doubles(json['n']),
      digests: _digests(json['d']),
    );
  }
}

final class OriginalPage {
  const OriginalPage({
    required this.diagram,
    required this.model,
    required this.file,
    required this.root,
    required this.digests,
  });

  final Map<String, String> diagram;

  final Map<String, String> model;

  final Map<String, String> file;

  final String? root;

  final Map<String, String> digests;

  String encode() => jsonEncode({
    'g': diagram,
    'm': model,
    if (file.isNotEmpty) 'f': file,
    'r': ?root,
    if (digests.isNotEmpty) 'd': digests,
  });

  static OriginalPage? of(Node n) {
    final json = _map(n.data[originalPageKey]);
    if (json == null) return null;
    return OriginalPage(
      diagram: _digests(json['g']),
      model: _digests(json['m']),
      file: _digests(json['f']),
      root: json['r'] is String ? json['r']! as String : null,
      digests: _digests(json['d']),
    );
  }
}

List<double> nodeBoxOf(Node n) => switch (n) {
  final BoxedNode b => [
    b.x,
    b.y,
    b.w,
    b.h,
    b.rotation,
    (b.flipH ? 1 : 0) + (b.flipV ? 2 : 0),
  ],
  ConnectorNode(from: FreeEndpoint(:final point)) => [point.x, point.y],
  _ => const [],
};

List<num> _numbers(List<double> v) => [
  for (final x in v) jsonNum((x * 10000).roundToDouble() / 10000),
];

Map<String, Object?>? _map(String? text) {
  if (text == null) return null;
  try {
    final v = jsonDecode(text);
    return v is Map<String, Object?> ? v : null;
  } on FormatException {
    return null;
  }
}

List<double> _doubles(Object? v, [int least = 0]) {
  final out = [
    if (v is List<Object?>)
      for (final e in v)
        if (e is num && e.isFinite) e.toDouble(),
  ];
  return out.length < least ? List.filled(least, 0) : out;
}

Map<String, String> _digests(Object? v) => {
  if (v is Map<String, Object?>)
    for (final MapEntry(:key, :value) in v.entries)
      if (value is String) key: value,
};
