library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:crypto/crypto.dart';

import '../recognition/text_recognizer.dart';

bool isHandwriting(Node node) =>
    node is InkNode && node.brush != InkBrush.highlighter;

List<InkNode> handwritingOn(Document document, NodeId page) => [
  for (final n in document.descendantsOf(page))
    if (n is InkNode && isHandwriting(n) && !document.isHidden(n.id)) n,
];

final class InkSheet {
  const InkSheet._({
    required this.page,
    required this.key,
    required this.points,
    required this.ends,
  });

  factory InkSheet.of(NodeId page, List<InkNode> ink) {
    final points = <double>[], ends = <int>[];
    for (final n in ink) {
      if (n.samples.isEmpty) continue;
      final sx = n.bw > 0 ? n.w / n.bw : 1.0, sy = n.bh > 0 ? n.h / n.bh : 1.0;
      for (final s in n.samples) {
        final p = n.toPage.apply(Vec2(s.x * sx, s.y * sy));
        points
          ..add(p.x)
          ..add(p.y);
      }
      ends.add(points.length ~/ 2);
    }
    final p = Float32List.fromList(points);
    final e = Int32List.fromList(ends);
    final digest = sha1.convert([
      ...p.buffer.asUint8List(),
      ...e.buffer.asUint8List(),
    ]);
    return InkSheet._(page: page, key: '$digest', points: p, ends: e);
  }

  final NodeId page;

  final String key;

  final Float32List points;

  final Int32List ends;

  bool get isEmpty => ends.isEmpty;

  List<Rect2> strokeBoxes() {
    final out = <Rect2>[];
    var i = 0;
    for (final end in ends) {
      var l = double.infinity, t = double.infinity;
      var r = double.negativeInfinity, b = double.negativeInfinity;
      for (; i < end; i++) {
        final x = points[2 * i], y = points[2 * i + 1];
        l = math.min(l, x);
        r = math.max(r, x);
        t = math.min(t, y);
        b = math.max(b, y);
      }
      out.add(Rect2.fromLTRB(l, t, r, b));
    }
    return out;
  }
}

typedef InkTextLine = ({String text, Rect2 box});

final class InkWords {
  InkWords(this.lines) : text = lines.map((l) => l.text).join('\n');

  static InkWords? fromJson(Object? json) {
    if (json is! List<Object?>) return null;
    final lines = <InkTextLine>[];
    for (final e in json) {
      if (e case [
        final String text,
        final num l,
        final num t,
        final num w,
        final num h,
      ]) {
        lines.add((
          text: text,
          box: Rect2.fromLTWH(
            l.toDouble(),
            t.toDouble(),
            w.toDouble(),
            h.toDouble(),
          ),
        ));
      } else {
        return null;
      }
    }
    return InkWords(lines);
  }

  static final InkWords none = InkWords(const []);

  final List<InkTextLine> lines;

  final String text;

  List<Rect2> boxesOf(int start, int end) {
    final out = <Rect2>[];
    var at = 0;
    for (final (:text, :box) in lines) {
      final from = math.max(start, at) - at;
      final to = math.min(end, at + text.length) - at;
      if (to > from) {
        out.add(
          Rect2.fromLTWH(
            box.left + box.width * from / text.length,
            box.top,
            box.width * (to - from) / text.length,
            box.height,
          ),
        );
      }
      at += text.length + 1;
    }
    return out;
  }

  List<Object?> toJson() => [
    for (final (:text, :box) in lines)
      [
        text,
        for (final v in [box.left, box.top, box.width, box.height])
          (v * 10).round() / 10,
      ],
  ];
}

InkWords inkWordsOf(List<InkTextLine> lines) {
  final sorted = [...lines]..sort((a, b) => a.box.top.compareTo(b.box.top));
  final rows = <List<InkTextLine>>[];
  for (final line in sorted) {
    final first = rows.isEmpty ? null : rows.last.first.box;
    if (first != null && line.box.top < first.top + first.height / 2) {
      rows.last.add(line);
    } else {
      rows.add([line]);
    }
  }
  return InkWords([
    for (final row in rows)
      ...row..sort((a, b) => a.box.left.compareTo(b.box.left)),
  ]);
}

InkTextLine inkTextIn(Rect2 area, RecognizedLine found) => (
  text: found.text,
  box: Rect2.fromLTWH(
    area.left + found.left * area.width,
    area.top + found.top * area.height,
    found.width * area.width,
    found.height * area.height,
  ),
);

typedef InkRequest = ({
  Uint8List bytes,
  Map<String, String> known,
  Set<String> done,
  int limit,
});

typedef InkTaken = ({
  Set<String> pages,
  Set<String> same,
  List<InkSheet> sheets,
  bool more,
});

InkTaken? takeInk(InkRequest request) {
  final Document document;
  try {
    document = BoardCodec.decode(request.bytes).document;
  } on BoardFormatException {
    return null;
  }
  final same = <String>{};
  final sheets = <InkSheet>[];
  var more = false;
  for (final p in document.pages) {
    final id = p.id.value;
    if (request.done.contains(id)) continue;
    if (sheets.length == request.limit) {
      more = true;
      break;
    }
    final sheet = InkSheet.of(p.id, handwritingOn(document, p.id));
    if (sheet.key == request.known[id]) {
      same.add(id);
    } else {
      sheets.add(sheet);
    }
  }
  return (
    pages: {for (final p in document.pages) p.id.value},
    same: same,
    sheets: sheets,
    more: more,
  );
}

final class InkFile {
  const InkFile({required this.pages, this.modifiedAt, this.language});

  static InkFile? decode(Uint8List bytes) {
    try {
      final json = jsonDecode(utf8.decode(bytes));
      if (json is! Map<String, Object?> || json['version'] != _version) {
        return null;
      }
      final pages = json['pages'], language = json['language'];
      if (pages is! Map<String, Object?>) return null;
      return InkFile(
        modifiedAt: DateTime.tryParse('${json['modifiedAt']}'),
        language: language is String ? language : null,
        pages: {
          for (final e in pages.entries)
            if (e.value case {'key': final String key, 'lines': final lines?})
              if (InkWords.fromJson(lines) case final words?)
                e.key: (key: key, words: words),
        },
      );
    } on FormatException {
      return null;
    }
  }

  static const int _version = 1;

  final Map<String, ({String key, InkWords words})> pages;

  final DateTime? modifiedAt;

  final String? language;

  Uint8List encode() => Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'version': _version,
        'modifiedAt': ?modifiedAt?.toIso8601String(),
        'language': ?language,
        'pages': {
          for (final e in pages.entries)
            e.key: {'key': e.value.key, 'lines': e.value.words.toJson()},
        },
      }),
    ),
  );
}
