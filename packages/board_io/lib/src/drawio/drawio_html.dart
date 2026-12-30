library;

import 'package:board_core/board_core.dart';

import 'drawio_style.dart';
import 'entities.dart';

RichText labelText(
  String value, {
  required bool html,
  void Function(String href)? onDroppedLink,
}) {
  if (value.isEmpty) return RichText.empty;
  if (!html) {
    return RichText.plain(
      value.replaceAll('\r\n', '\n').replaceAll('\r', '\n'),
    );
  }
  return (_HtmlReader(onDroppedLink)..read(value)).result();
}

RichText withRunDefaults(
  RichText text, {
  bool? bold,
  bool? italic,
  bool? underline,
  bool? strike,
}) => RichText([
  for (final r in text.runs)
    TextRun(
      r.text,
      bold: r.bold ?? bold,
      italic: r.italic ?? italic,
      underline: r.underline ?? underline,
      strike: r.strike ?? strike,
      code: r.code,
      color: r.color,
      size: r.size,
      link: r.link,
    ),
]);

const Set<String> _blocks = {
  'div',
  'p',
  'li',
  'ul',
  'ol',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'tr',
  'table',
  'blockquote',
  'pre',
  'section',
  'article',
  'header',
  'footer',
  'dl',
  'dt',
  'dd',
  'hr',
};

const Set<String> _void = {
  'br',
  'img',
  'hr',
  'input',
  'meta',
  'wbr',
  'col',
  'area',
  'link',
  'source',
  'embed',
  'param',
  'track',
  'base',
};

const Set<String> _skipContent = {'script', 'style', 'head', 'title'};

final class _Frame {
  _Frame(this.name);
  final String name;
  bool bold = false, italic = false, underline = false, strike = false;
  ColorValue? color;
  double? size;
  String? link;
}

const List<double> _fontSizes = [10, 13, 16, 18, 24, 32, 48];

const List<double> _headingSizes = [24, 18, 14, 12, 10, 8];

final RegExp _styleSize = RegExp(r'(?:^|[;\s])font-size\s*:\s*([\d.]+)(px|pt)');
final RegExp _styleColor = RegExp(r'(?:^|[;\s])color\s*:\s*([^;]+)');

double? _letterSize(double? size) =>
    size != null && size >= 1 && size <= 1000 ? size : null;

final class _HtmlReader {
  _HtmlReader(this._onDroppedLink);

  final void Function(String href)? _onDroppedLink;
  final List<TextRun> _runs = [];
  final List<_Frame> _frames = [];
  bool _needBreak = false;
  bool _atLineStart = true;

  bool _justBroke = false;
  bool _pendingSpace = false;

  TextRun? _spaceRun;
  String? _skipUntil;

  void read(String s) {
    var i = 0;
    final n = s.length;
    while (i < n) {
      final lt = s.indexOf('<', i);
      final textEnd = lt < 0 ? n : lt;
      if (textEnd > i) _text(s.substring(i, textEnd));
      if (lt < 0) break;
      if (s.startsWith('<!--', lt)) {
        final close = s.indexOf('-->', lt + 4);
        i = close < 0 ? n : close + 3;
        continue;
      }
      final gt = s.indexOf('>', lt + 1);
      if (gt < 0) {
        _text(s.substring(lt));
        break;
      }
      _tag(s.substring(lt + 1, gt));
      i = gt + 1;
    }
  }

  RichText result() {
    while (_runs.isNotEmpty) {
      final last = _runs.last;
      final trimmed = last.text.trimRight();
      if (trimmed == last.text) break;
      if (trimmed.isEmpty) {
        _runs.removeLast();
      } else {
        _runs[_runs.length - 1] = last.withText(trimmed);
        break;
      }
    }
    return RichText(_runs);
  }

  void _tag(String body) {
    var t = body.trim();
    if (t.isEmpty || t.startsWith('!') || t.startsWith('?')) return;
    final closing = t.startsWith('/');
    if (closing) t = t.substring(1).trimLeft();
    final selfClosing = t.endsWith('/');
    if (selfClosing) t = t.substring(0, t.length - 1);
    final nameEnd = t.indexOf(RegExp(r'[\s/]'));
    final name = (nameEnd < 0 ? t : t.substring(0, nameEnd)).toLowerCase();
    final attrs = nameEnd < 0 ? '' : t.substring(nameEnd);

    if (_skipUntil != null) {
      if (closing && name == _skipUntil) _skipUntil = null;
      return;
    }
    if (closing) {
      for (var k = _frames.length - 1; k >= 0; k--) {
        if (_frames[k].name == name) {
          _frames.removeRange(k, _frames.length);
          break;
        }
      }
      if (_blocks.contains(name)) _needBreak = true;
      if (name == 'td' || name == 'th') {
        if (_justBroke) {
          _runs.removeLast();
          _atLineStart = _runs.isEmpty || _endsWithNewline;
        }
        _space();
      }
      _justBroke = false;
      return;
    }
    if (_skipContent.contains(name) && !selfClosing) {
      _skipUntil = name;
      return;
    }
    if (name == 'br') {
      if (_needBreak && _runs.isNotEmpty && !_endsWithNewline) _newline();
      _newline();
      _justBroke = true;
      return;
    }
    if (_blocks.contains(name)) _blockBreak();
    if (_void.contains(name) || selfClosing) return;
    if (name == 'li') {
      _emit('• ');
      _atLineStart = true;
    }

    final frame = _Frame(name);
    switch (name) {
      case 'b' || 'strong':
        frame.bold = true;
      case 'i' || 'em':
        frame.italic = true;
      case 'u' || 'ins':
        frame.underline = true;
      case 's' || 'strike' || 'del':
        frame.strike = true;
      case 'th':
        frame.bold = true;
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        frame.bold = true;
        frame.size = _headingSizes[name.codeUnitAt(1) - 0x31];
      case 'font':
        frame.color = _color(_attr(attrs, 'color'));
        final step = int.tryParse(_attr(attrs, 'size') ?? '');
        if (step != null && step >= 1 && step <= 7) {
          frame.size = _fontSizes[step - 1];
        }
      case 'a':
        final href = _attr(attrs, 'href');
        if (href != null && href.isNotEmpty) {
          final safe = sanitizeLink(decodeHtmlReferences(href));
          if (safe == null) {
            _onDroppedLink?.call(href);
          } else {
            frame.link = safe;
          }
        }
    }
    final style = _attr(attrs, 'style')?.toLowerCase();
    if (style != null) {
      if (RegExp(r'font-weight\s*:\s*(bold|[6-9]00)').hasMatch(style)) {
        frame.bold = true;
      }
      if (RegExp(r'font-style\s*:\s*italic').hasMatch(style)) {
        frame.italic = true;
      }
      if (style.contains('underline')) frame.underline = true;
      if (style.contains('line-through')) frame.strike = true;
      final color = _styleColor.firstMatch(style)?.group(1);
      frame.color = _color(color) ?? frame.color;
      final size = _styleSize.firstMatch(style);
      if (size != null) {
        final n = double.tryParse(size.group(1)!) ?? 0;
        final pixels = size.group(2) == 'pt' ? n * 4 / 3 : n;
        frame.size = _letterSize(pixels) ?? frame.size;
      }
    }
    _frames.add(frame);
  }

  ColorValue? _color(String? raw) => parseDrawioColor(raw).color;

  void _space() {
    if (_pendingSpace) return;
    _pendingSpace = true;
    _spaceRun = _styled(' ');
  }

  void _text(String raw) {
    if (_skipUntil != null) return;
    final buffer = StringBuffer();
    final lines = raw.trim().contains('\n') ? raw.trim().split('\n') : null;
    if (lines != null && !_inTable) {
      for (final (i, line) in lines.indexed) {
        if (i > 0) _newline();
        _text(line);
      }
      return;
    }
    for (final rune in raw.runes) {
      if (rune == 0x20 ||
          rune == 0x09 ||
          rune == 0x0A ||
          rune == 0x0D ||
          rune == 0x0C) {
        _space();
        continue;
      }
      if (_needBreak) {
        _needBreak = false;
        if (buffer.isEmpty && _runs.isNotEmpty && !_endsWithNewline) {
          _newline();
        }
      }
      if (_pendingSpace && !_atLineStart) {
        final space = _spaceRun;
        if (buffer.isNotEmpty || space == null || _sameStyle(space)) {
          buffer.write(' ');
        } else {
          _runs.add(space);
        }
      }
      _pendingSpace = false;
      buffer.writeCharCode(rune);
      _atLineStart = false;
    }
    if (buffer.isEmpty) return;
    _justBroke = false;
    _emit(decodeHtmlReferences(buffer.toString()).replaceAll('\u00A0', ' '));
  }

  void _newline() {
    _emit('\n');
    _atLineStart = true;
    _pendingSpace = false;
    _needBreak = false;
  }

  void _blockBreak() {
    if (_runs.isNotEmpty && !_endsWithNewline) _newline();
    _needBreak = false;
    _atLineStart = true;
    _pendingSpace = false;
  }

  bool get _inTable => _frames.any((f) => f.name == 'table');

  bool get _endsWithNewline =>
      _runs.isNotEmpty && _runs.last.text.endsWith('\n');

  void _emit(String text) {
    if (text.isEmpty) return;
    _runs.add(_styled(text));
  }

  TextRun _styled(String text) {
    var bold = false, italic = false, underline = false, strike = false;
    ColorValue? color;
    double? size;
    String? link;
    for (final f in _frames) {
      bold |= f.bold;
      italic |= f.italic;
      underline |= f.underline;
      strike |= f.strike;
      color = f.color ?? color;
      size = f.size ?? size;
      link = f.link ?? link;
    }
    return TextRun(
      text,
      bold: bold ? true : null,
      italic: italic ? true : null,
      underline: underline ? true : null,
      strike: strike ? true : null,
      color: color,
      size: size,
      link: link,
    );
  }

  bool _sameStyle(TextRun run) {
    final now = _styled('');
    return run.bold == now.bold &&
        run.italic == now.italic &&
        run.underline == now.underline &&
        run.strike == now.strike &&
        run.color == now.color &&
        run.size == now.size &&
        run.link == now.link;
  }
}

String? _attr(String attrs, String name) {
  final m = RegExp(
    '(?:^|\\s)$name\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\'|([^\\s"\'>]+))',
    caseSensitive: false,
  ).firstMatch(attrs);
  if (m == null) return null;
  return m.group(1) ?? m.group(2) ?? m.group(3);
}
