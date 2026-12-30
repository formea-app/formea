library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'diagram_writer.dart';
import 'graph_fit.dart';
import 'sequence_diagram.dart';

final class PlacedColumn {
  PlacedColumn._(this.participant, this.width);

  final SequenceParticipant participant;

  final double width;

  double x = 0;

  double top = 0, bottom = double.nan;

  int box = -1;

  final List<PlacedBar> bars = [];

  Rect2 get rect => Rect2.fromLTRB(x - width / 2, top, x + width / 2, bottom);
}

final class PlacedBar {
  PlacedBar._(double x, double top)
    : rect = Rect2.fromLTWH(x - _barWidth / 2, top, _barWidth, 0);

  Rect2 rect;

  bool _open = true;

  void _close(double bottom) {
    _open = false;
    final end = math.max(bottom, rect.top + _leastBar);
    rect = Rect2.fromLTRB(rect.left, rect.top, rect.right, end);
  }
}

typedef PlacedMessage = ({
  SequenceMessage message,
  int from,
  int to,
  double y,
  double endY,
  double loop,
});

sealed class PlacedItem {
  PlacedItem(this.frame);

  final int frame;
}

final class PlacedFrame extends PlacedItem {
  PlacedFrame._(super.frame, this.kind, this.rect);

  final String kind;

  Rect2 rect;

  final List<double> dividers = [];

  final List<({String text, Rect2 rect})> guards = [];
}

final class PlacedNote extends PlacedItem {
  PlacedNote._(super.frame, this.text, this.rect);

  final String text;

  final Rect2 rect;
}

const double _barWidth = 12, _barStep = 6, _leastBar = 14;

const double _leastWidth = 100, _mostWidth = 190, _between = 40;

const double _beside = 12;

const double _leastNote = 90, _mostNote = 200;

const double _leastLoop = 36, _loopHeight = 34;

const double _figureWidth = 30, _figureHeight = 52, _figureGap = 4;

const double _tab = 26, _framePad = 10, _tabWord = 64;

const double _boxPad = 14, _boxTitle = 30;

final class SequenceLayout {
  SequenceLayout(this.c, this.diagram) {
    _index = {for (final (i, p) in diagram.participants.indexed) p.id: i};
    _heads();
    _spread();
    for (final p in columns) {
      if (p.participant.created) p.top = double.nan;
    }
    _y = headHeight + 8;
    _walk(diagram.steps, -1);
    _finish();
  }

  static const double leastHead = 40;

  final EditorController c;

  final SequenceDiagram diagram;

  final List<PlacedColumn> columns = [];

  final List<({String name, Rect2 rect})> boxes = [];

  final List<PlacedItem> items = [];

  final List<PlacedMessage> messages = [];

  double headHeight = leastHead;

  late final Rect2 bounds;

  late final Map<String, int> _index;
  final Map<SequenceNote, ({double w, double h})> _notes = Map.identity();
  final Map<SequenceFrame, (double, double)> _reaches = Map.identity();
  int _frames = 0;

  final Map<int, double> _loops = {};

  final List<double> _edges = [];

  double _y = 0;

  PlacedMessage? _last;

  Rect2 figureOf(PlacedColumn column) => Rect2.fromLTWH(
    column.x - _figureWidth / 2,
    column.top - _figureGap - _figureHeight,
    _figureWidth,
    _figureHeight,
  );

  void _heads() {
    const pad = 2 * 8 + 4;
    final style = ShapeNode(
      NodeId.root,
      Props(c.shapeProps('uml.lifeline', const Rect2.fromLTRB(0, 0, 100, 100))),
    ).textStyle;
    for (final p in diagram.participants) {
      TextLayoutResult measure(double width) => c.scene.textMeasurer.layout(
        TextLayoutRequest(
          text: RichText.plain(p.label),
          style: style,
          maxWidth: width,
        ),
      );
      final width = (measure(double.infinity).width + pad)
          .ceilToDouble()
          .clamp(_leastWidth, _mostWidth)
          .toDouble();
      headHeight = math.max(headHeight, measure(width - pad).height + 14);
      columns.add(PlacedColumn._(p, width));
    }
    headHeight = headHeight.ceilToDouble();
  }

  void _spread() {
    final n = columns.length;
    final gaps = [
      for (var i = 0; i + 1 < n; i++)
        (columns[i].width + columns[i + 1].width) / 2 +
            _between +
            (columns[i].participant.group == columns[i + 1].participant.group
                ? 0
                : 2 * _boxPad),
    ];
    void ask(int i, double room) {
      if (i >= 0 && i < gaps.length) gaps[i] = math.max(gaps[i], room);
    }

    final wide = <({int from, int to, double room})>[];
    for (final step in _all(diagram.steps)) {
      switch (step) {
        case SequenceMessage(:final from, :final to, :final text):
          final a = _index[from]!, b = _index[to]!;
          final label = _label(text).w;
          if (a == b) {
            final out = _loop(text) + label / 2 + _beside;
            _loops[a] = math.max(_loops[a] ?? 0, out);
            final shut =
                a < gaps.length &&
                columns[a].participant.group.isNotEmpty &&
                columns[a].participant.group !=
                    columns[a + 1].participant.group;
            ask(
              a,
              out + (shut ? columns[a + 1].width / 2 + 2 * _boxPad : _beside),
            );
          } else {
            final room = label + 2 * _barWidth + 2 * _beside;
            wide.add((from: math.min(a, b), to: math.max(a, b), room: room));
          }
        case SequenceNote(:final side, :final first, :final last, :final text):
          final a = _index[first]!, b = _index[last]!;
          final line = lineWidth(c, text.split('\n').reduce(_longer)) + 34;
          final w = line.clamp(_leastNote, _mostNote).ceilToDouble();
          _notes[step] = (w: w, h: 0);
          final room = w + 2 * _beside + _barWidth;
          if (side == SequenceSide.right) ask(a, room);
          if (side == SequenceSide.left) ask(a - 1, room);
          if (side == SequenceSide.over && a == b) {
            ask(a, w / 2 + 2 * _beside);
            ask(a - 1, w / 2 + 2 * _beside);
          }
        case SequenceActivation() || SequenceFrame():
          break;
      }
    }
    wide.sort((p, q) => (p.to - p.from).compareTo(q.to - q.from));
    for (final m in wide) {
      var room = 0.0;
      for (var i = m.from; i < m.to; i++) {
        room += gaps[i];
      }
      if (room >= m.room) continue;
      for (var i = m.from; i < m.to; i++) {
        gaps[i] += (m.room - room) / (m.to - m.from);
      }
    }
    for (var i = 1; i < n; i++) {
      columns[i].x = columns[i - 1].x + gaps[i - 1].ceilToDouble();
    }
    for (final (i, k) in columns.indexed) {
      final name = k.participant.group;
      if (name.isEmpty) continue;
      if (i == 0 || columns[i - 1].participant.group != name) {
        _edges.add(k.x - k.width / 2 - _boxPad);
      }
      if (i + 1 == n || columns[i + 1].participant.group != name) {
        _edges.add(_right(i) + _boxPad);
      }
    }
  }

  double _right(int i) =>
      columns[i].x + math.max(columns[i].width / 2, _loops[i] ?? 0);

  static String _longer(String a, String b) => b.length > a.length ? b : a;

  static Iterable<SequenceStep> _all(List<SequenceStep> steps) sync* {
    for (final s in steps) {
      yield s;
      if (s is SequenceFrame) {
        for (final part in s.parts) {
          yield* _all(part.steps);
        }
      }
    }
  }

  ({double w, double h}) _label(String text) {
    if (text.isEmpty) return (w: 0, h: 0);
    final r = c.scene.textMeasurer.layout(
      TextLayoutRequest(
        text: RichText.plain(text),
        style: const TextStyleSpec(fontSize: TextStyleSpec.connectorFontSize),
      ),
    );
    return (w: r.width, h: r.height);
  }

  double _loop(String text) =>
      math.max(_leastLoop, _label(text).w / 2 + _barWidth + 6);

  Rect2 _noteAcross(SequenceNote note) {
    final a = columns[_index[note.first]!].x, b = columns[_index[note.last]!].x;
    final w = _notes[note]!.w;
    final lo = math.min(a, b), hi = math.max(a, b);
    return switch (note.side) {
      SequenceSide.right => Rect2.fromLTWH(a + _barWidth + 4, 0, w, 0),
      SequenceSide.left => Rect2.fromLTWH(a - _barWidth - 4 - w, 0, w, 0),
      SequenceSide.over when a == b => Rect2.fromLTWH(a - w / 2, 0, w, 0),
      SequenceSide.over => Rect2.fromLTRB(lo - 24, 0, hi + 24, 0),
    };
  }

  (double, double) _reach(SequenceFrame frame) {
    if (_reaches[frame] case final known?) return known;
    var lo = double.infinity, hi = double.negativeInfinity;
    var first = columns.length;
    void around(double a, double b) {
      lo = math.min(lo, math.min(a, b));
      hi = math.max(hi, math.max(a, b));
    }

    void line(String id) {
      final i = _index[id]!;
      first = math.min(first, i);
      around(columns[i].x - 20, columns[i].x + 20);
    }

    for (final part in frame.parts) {
      for (final step in part.steps) {
        switch (step) {
          case SequenceMessage(:final from, :final to, :final text):
            line(from);
            line(to);
            if (from == to) {
              final x = columns[_index[from]!].x;
              around(x, x + _loop(text) + _label(text).w / 2 + 6);
            }
          case SequenceActivation(:final participant):
            line(participant);
          case SequenceNote():
            final r = _noteAcross(step);
            line(step.first);
            line(step.last);
            around(r.left, r.right);
          case SequenceFrame():
            final (a, b) = _reach(step);
            around(a, b);
            first = math.min(
              first,
              columns.indexWhere((k) => k.x > a).clamp(0, columns.length - 1),
            );
        }
      }
    }
    if (hi < lo) {
      first = 0;
      around(columns.first.x - 20, columns.last.x + 20);
    }
    lo = math.min(lo - _framePad, columns[first].x - _tabWord);
    hi = math.max(hi + _framePad, lo + 2 * _tabWord + _framePad);
    return _reaches[frame] = (lo, hi);
  }

  void _walk(List<SequenceStep> steps, int frame) {
    for (final step in steps) {
      switch (step) {
        case final SequenceMessage m:
          _message(m);
        case final SequenceActivation a:
          _activation(a);
        case final SequenceNote n:
          _note(n, frame);
        case final SequenceFrame f:
          _frame(f, frame);
      }
    }
  }

  void _message(SequenceMessage m) {
    final from = _index[m.from]!, to = _index[m.to]!;
    final target = columns[to];
    final label = _label(m.text).h;
    final loop = from == to ? _loop(m.text) : 0.0;
    var above = math.max(20.0, label / 2 + 12), below = label / 2 + 8;
    if (target.top.isNaN) {
      final figure = target.participant.person ? _figureHeight : 0;
      above = math.max(above, headHeight / 2 + figure + 12);
      below = math.max(below, headHeight / 2 + 4);
      target.top = _y + above - headHeight / 2;
    }
    if (loop > 0) above = 20;
    final y = _y + above;
    final endY = loop > 0 ? y + math.max(_loopHeight, label + 18) : y;
    final placed = (
      message: m,
      from: from,
      to: to,
      y: y,
      endY: endY,
      loop: loop,
    );
    messages.add(placed);
    if (m.opens) _open(target, endY);
    if (m.closes) _close(columns[from], y + 4);
    if (m.destroys.isNotEmpty) {
      final column = columns[_index[m.destroys]!];
      while (_close(column, endY + 4)) {}
      column.bottom = endY + 14;
      below = math.max(below, 18);
    }
    _y = endY + below;
    _last = placed;
  }

  void _open(PlacedColumn column, double y) {
    final depth = column.bars.where((b) => b._open).length;
    column.bars.add(PlacedBar._(column.x + depth * _barStep, y));
  }

  bool _close(PlacedColumn column, double y) {
    final open = column.bars.where((b) => b._open).lastOrNull;
    open?._close(y);
    return open != null;
  }

  void _activation(SequenceActivation a) {
    final i = _index[a.participant]!;
    final column = columns[i];
    final last = _last;
    final mine = last != null && (last.to == i || last.from == i);
    if (a.open) {
      _open(column, mine && last.to == i ? last.endY : _y + 4);
      return;
    }
    if (_close(column, mine ? last.y + 6 : _y)) {
      _y = math.max(_y, column.bars.map((b) => b.rect.bottom).reduce(math.max));
    }
  }

  void _note(SequenceNote note, int frame) {
    final across = _noteAcross(note);
    final probe = ShapeNode(
      NodeId.root,
      Props(
        c.shapeProps(
          'uml.note',
          Rect2.fromLTWH(0, 0, across.width, 40),
          extra: {K.text: RichText.plain(note.text).toJson()},
        ),
      ),
    );
    final h = math.max(34, c.scene.sizeForText(probe).h).ceilToDouble();
    final top = _y + 8;
    items.add(
      PlacedNote._(
        frame,
        note.text,
        Rect2.fromLTRB(across.left, top, across.right, top + h),
      ),
    );
    _y = top + h + 4;
    _last = null;
  }

  void _frame(SequenceFrame f, int around) {
    final (left, right) = _reach(f);
    final top = _y + 12;
    final placed = PlacedFrame._(
      around,
      f.kind,
      Rect2.fromLTRB(left, top, right, top + _tab),
    );
    items.add(placed);
    final index = _frames++;
    final tab = c.scene
        .shapeGeometry(
          ShapeNode(NodeId.root, Props(c.shapeProps('uml.frame', placed.rect))),
        )
        .textBox;
    for (final (i, part) in f.parts.indexed) {
      _last = null;
      var under = top + _tab;
      var line = top;
      if (i > 0) {
        line = _y + 8;
        placed.dividers.add(line);
        under = line + 6;
      }
      if (part.guard.isNotEmpty) {
        final from = i > 0 ? left + 6 : left + tab.right + _beside;
        final rect = _guard('[${part.guard}]', from, right - 6, line + 2);
        placed.guards.add((text: '[${part.guard}]', rect: rect));
        under = math.max(under, rect.bottom);
      }
      _y = under;
      _walk(part.steps, index);
    }
    final bottom = _y + 8;
    placed.rect = Rect2.fromLTRB(left, top, right, bottom);
    _y = bottom + 4;
    _last = null;
  }

  Rect2 _guard(String text, double from, double to, double y) {
    final stops = [
      for (final x in [...columns.map((k) => k.x), ..._edges])
        if (x > from - 8 && x < to) x,
    ]..sort();
    var start = from;
    (double, double)? best;
    final whole = textSize(c, text, double.maxFinite).width;
    for (final (i, x) in [...stops, to + 8].indexed) {
      final end = x - 8;
      final room = end - start;
      if (best == null || room > best.$2 - best.$1) best = (start, end);
      if (room >= whole) break;
      if (i < stops.length) start = x + 8;
    }
    final room = math.max(40.0, best!.$2 - best.$1);
    final size = textSize(c, text, room);
    return Rect2.fromLTWH(best.$1, y, size.width, size.height);
  }

  void _finish() {
    final end = _y + 16;
    for (final column in columns) {
      if (column.top.isNaN) column.top = 0;
      if (column.bottom.isNaN) column.bottom = end;
      while (_close(column, column.bottom - 8)) {}
    }
    Rect2 whole(PlacedColumn k) =>
        k.participant.person ? k.rect.union(figureOf(k)) : k.rect;
    Rect2 inBox(int i) {
      final r = whole(columns[i]);
      return Rect2.fromLTRB(
        r.left,
        r.top,
        math.max(r.right, _right(i)),
        r.bottom,
      ).inflate(_boxPad);
    }

    for (var i = 0; i < columns.length; i++) {
      final name = columns[i].participant.group;
      if (name.isEmpty) continue;
      if (i > 0 && columns[i - 1].participant.group == name) {
        columns[i].box = boxes.length - 1;
        final box = boxes.removeLast();
        final more = inBox(i);
        boxes.add((name: name, rect: box.rect.union(more)));
        continue;
      }
      columns[i].box = boxes.length;
      final own = inBox(i);
      final top = math.min(0, own.top) - (_boxTitle - _boxPad);
      boxes.add((
        name: name,
        rect: Rect2.fromLTRB(own.left, top, own.right, end + _boxPad),
      ));
    }
    var all = columns.map(whole).reduce((a, b) => a.union(b));
    for (final b in boxes) {
      all = all.union(b.rect);
    }
    for (final item in items) {
      all = all.union(switch (item) {
        PlacedFrame(:final rect) || PlacedNote(:final rect) => rect,
      });
    }
    for (final m in messages) {
      if (m.loop == 0) continue;
      final x = columns[m.from].x + m.loop + _label(m.message.text).w / 2 + 4;
      all = all.union(Rect2.fromLTRB(x - 1, m.y, x, m.endY));
    }
    bounds = all;
  }
}
