library;

import 'dart:convert';

const String sessionHeader = 'X-AmplifyGen3-Session',
    setSessionHeader = 'x-amplifygen3-set-session';

typedef SetCookie = ({String name, String value, bool expired});

final RegExp _split = RegExp(r',(?=\s*[^;,=\s]+=)');

List<SetCookie> parseSetCookie(String header, {DateTime? now}) {
  final out = <SetCookie>[];
  for (final raw in header.split(_split)) {
    final parts = raw.split(';');
    final pair = parts.first.trim();
    final eq = pair.indexOf('=');
    if (eq <= 0) continue;
    final name = pair.substring(0, eq).trim();
    var value = pair.substring(eq + 1).trim();
    if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
      value = value.substring(1, value.length - 1);
    }
    var expired = value.isEmpty;
    for (final attr in parts.skip(1)) {
      final a = attr.trim();
      final lower = a.toLowerCase();
      if (lower.startsWith('max-age=')) {
        final age = int.tryParse(a.substring(8).trim());
        if (age != null && age <= 0) expired = true;
      } else if (lower.startsWith('expires=') && now != null) {
        final when = _parseHttpDate(a.substring(8).trim());
        if (when != null && !when.isAfter(now)) expired = true;
      }
    }
    out.add((name: name, value: value, expired: expired));
  }
  return out;
}

Map<String, String> applySetCookie(
  Map<String, String> jar,
  String? header, {
  DateTime? now,
}) {
  if (header == null || header.isEmpty) return jar;
  final next = Map.of(jar);
  for (final c in parseSetCookie(header, now: now)) {
    if (c.expired) {
      next.remove(c.name);
    } else {
      next[c.name] = c.value;
    }
  }
  return next;
}

Map<String, String> applySetSession(
  Map<String, String> jar,
  String? value, {
  DateTime? now,
}) {
  if (value == null || value.isEmpty) return jar;
  final Object? lines;
  try {
    lines = jsonDecode(value);
  } on FormatException {
    return jar;
  }
  if (lines is! List<Object?>) return jar;
  var next = jar;
  for (final line in lines) {
    if (line is String) next = applySetCookie(next, line, now: now);
  }
  return next;
}

String? cookieHeader(Map<String, String> jar) => jar.isEmpty
    ? null
    : [for (final e in jar.entries) '${e.key}=${e.value}'].join('; ');

const List<String> _months = [
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec',
];

DateTime? _parseHttpDate(String s) {
  final m = RegExp(
    r'(\d{1,2})[ -]([A-Za-z]{3})[ -](\d{2,4}) (\d{2}):(\d{2}):(\d{2})',
  ).firstMatch(s);
  if (m == null) return null;
  final month = _months.indexOf(m.group(2)!.toLowerCase());
  if (month < 0) return null;
  var year = int.parse(m.group(3)!);
  if (year < 100) year += year < 70 ? 2000 : 1900;
  return DateTime.utc(
    year,
    month + 1,
    int.parse(m.group(1)!),
    int.parse(m.group(4)!),
    int.parse(m.group(5)!),
    int.parse(m.group(6)!),
  );
}
