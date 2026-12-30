library;

void writeCanonicalJson(
  StringBuffer out,
  Object? value, {
  List<String> leadingKeys = const [],
}) {
  switch (value) {
    case null:
      out.write('null');
    case bool():
      out.write(value ? 'true' : 'false');
    case num():
      out.write(canonicalNumber(value));
    case String():
      writeJsonString(out, value);
    case List<Object?>():
      out.write('[');
      for (var i = 0; i < value.length; i++) {
        if (i > 0) out.write(',');
        writeCanonicalJson(out, value[i]);
      }
      out.write(']');
    case Map<String, Object?>():
      out.write('{');
      var first = true;
      void entry(String key) {
        if (!first) out.write(',');
        first = false;
        writeJsonString(out, key);
        out.write(':');
        writeCanonicalJson(out, value[key]);
      }

      for (final key in leadingKeys) {
        if (value.containsKey(key)) entry(key);
      }
      final rest = [
        for (final key in value.keys)
          if (!leadingKeys.contains(key)) key,
      ]..sort();
      rest.forEach(entry);
      out.write('}');
    default:
      throw ArgumentError.value(value, 'value', 'not a JSON value');
  }
}

String canonicalNumber(num v) {
  if (v is int) return v.toString();
  final d = v.toDouble();
  if (!d.isFinite) return 'null';
  if (d == d.truncateToDouble()) {
    if (d.abs() < 9007199254740992) return d.toInt().toString();
    final s = d.toString();
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
  return d.toString();
}

void writeJsonString(StringBuffer out, String s) {
  out.write('"');
  var start = 0;
  final n = s.length;
  for (var i = 0; i < n; i++) {
    final c = s.codeUnitAt(i);
    String? escape;
    if (c < 0x20) {
      escape = switch (c) {
        0x08 => r'\b',
        0x09 => r'\t',
        0x0A => r'\n',
        0x0C => r'\f',
        0x0D => r'\r',
        _ => _unicodeEscape(c),
      };
    } else if (c == 0x22) {
      escape = r'\"';
    } else if (c == 0x5C) {
      escape = r'\\';
    } else if (c >= 0xD800 && c <= 0xDFFF) {
      final isLead = c <= 0xDBFF;
      final paired = isLead
          ? i + 1 < n && _isTrail(s.codeUnitAt(i + 1))
          : i > 0 && _isLead(s.codeUnitAt(i - 1));
      if (!paired) escape = _unicodeEscape(c);
    }
    if (escape != null) {
      if (start < i) out.write(s.substring(start, i));
      out.write(escape);
      start = i + 1;
    }
  }
  if (start < n) out.write(s.substring(start));
  out.write('"');
}

bool _isLead(int c) => c >= 0xD800 && c <= 0xDBFF;
bool _isTrail(int c) => c >= 0xDC00 && c <= 0xDFFF;

String _unicodeEscape(int c) => '\\u${c.toRadixString(16).padLeft(4, '0')}';

bool jsonDepthAtMost(Object? value, int maxDepth) {
  final stack = <(Object?, int)>[(value, 0)];
  while (stack.isNotEmpty) {
    final (v, depth) = stack.removeLast();
    switch (v) {
      case List<Object?>():
        if (depth + 1 > maxDepth) return false;
        for (final e in v) {
          if (e is List || e is Map) stack.add((e, depth + 1));
        }
      case Map<Object?, Object?>():
        if (depth + 1 > maxDepth) return false;
        for (final e in v.values) {
          if (e is List || e is Map) stack.add((e, depth + 1));
        }
      default:
        break;
    }
  }
  return true;
}
