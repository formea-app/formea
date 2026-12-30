library;

import 'package:board_core/board_core.dart';

typedef Excerpt = ({String before, String match, String after});

const int excerptBefore = 24, excerptAfter = 80;

Excerpt excerptOf(String text, TextMatch match) {
  var from = match.start - excerptBefore;
  if (from > 0) {
    final space = text.indexOf(_space, from);
    if (space >= 0 && space < match.start) from = space + 1;
    from = _whole(text, from);
  } else {
    from = 0;
  }
  var to = match.end + excerptAfter;
  if (to < text.length) {
    final space = text.lastIndexOf(_space, to);
    if (space > match.end) to = space;
    to = _whole(text, to);
  } else {
    to = text.length;
  }
  final before = _line(text.substring(from, match.start)).trimLeft();
  final after = _line(text.substring(match.end, to)).trimRight();
  return (
    before: '${from > 0 ? '…' : ''}$before',
    match: _line(text.substring(match.start, match.end)),
    after: '$after${to < text.length ? '…' : ''}',
  );
}

final RegExp _space = RegExp(r'\s');

final RegExp _cut = RegExp('[\u0002\u00AD\uFFFE]\\s*');

final RegExp _nothing = RegExp('[\u0000-\u0008\u000E-\u001F\u00AD\uFFFE]');
final RegExp _spaces = RegExp(r'\s+');

String _line(String s) =>
    s.replaceAll(_cut, '').replaceAll(_nothing, '').replaceAll(_spaces, ' ');

int _whole(String s, int at) {
  if (at <= 0 || at >= s.length) return at;
  final unit = s.codeUnitAt(at);
  return unit >= 0xDC00 && unit <= 0xDFFF ? at - 1 : at;
}
