library;

import 'dart:convert';
import 'dart:typed_data';

final class PackJsonReader {
  PackJsonReader(this.bytes);

  final Uint8List bytes;

  int pos = 0;

  static const int maxDepth = 64;

  void skipSpace() {
    final b = bytes;
    while (pos < b.length) {
      final c = b[pos];
      if (c == 0x20 || c == 0x0A || c == 0x0D || c == 0x09) {
        pos++;
      } else {
        break;
      }
    }
  }

  void skipBom() {
    if (pos == 0 &&
        bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      pos = 3;
    }
  }

  int peek() {
    skipSpace();
    return pos < bytes.length ? bytes[pos] : -1;
  }

  void expect(int c) {
    if (peek() != c) {
      throw FormatException('expected "${String.fromCharCode(c)}"', null, pos);
    }
    pos++;
  }

  void readObject(void Function(String key) onMember) {
    expect(0x7B);
    if (peek() == 0x7D) {
      pos++;
      return;
    }
    while (true) {
      final key = string();
      expect(0x3A);
      onMember(key);
      final c = peek();
      pos++;
      if (c == 0x2C) continue;
      if (c == 0x7D) return;
      throw FormatException('expected "," or "}"', null, pos - 1);
    }
  }

  void readArray(void Function(int index) onElement) {
    expect(0x5B);
    if (peek() == 0x5D) {
      pos++;
      return;
    }
    var i = 0;
    while (true) {
      onElement(i++);
      final c = peek();
      pos++;
      if (c == 0x2C) continue;
      if (c == 0x5D) return;
      throw FormatException('expected "," or "]"', null, pos - 1);
    }
  }

  Object? value([int depth = 0]) {
    if (depth > maxDepth) throw FormatException('nested too deeply', null, pos);
    switch (peek()) {
      case 0x7B:
        final map = <String, Object?>{};
        readObject((k) => map[k] = value(depth + 1));
        return map;
      case 0x5B:
        final list = <Object?>[];
        readArray((_) => list.add(value(depth + 1)));
        return list;
      case 0x22:
        return string();
      case 0x74:
        _literal('true');
        return true;
      case 0x66:
        _literal('false');
        return false;
      case 0x6E:
        _literal('null');
        return null;
      case -1:
        throw FormatException('unexpected end', null, pos);
      default:
        return number();
    }
  }

  void skip([int depth = 0]) {
    if (depth > maxDepth) throw FormatException('nested too deeply', null, pos);
    switch (peek()) {
      case 0x7B:
        readObject((_) => skip(depth + 1));
      case 0x5B:
        readArray((_) => skip(depth + 1));
      case 0x22:
        _stringEnd();
      case 0x74:
        _literal('true');
      case 0x66:
        _literal('false');
      case 0x6E:
        _literal('null');
      case -1:
        throw FormatException('unexpected end', null, pos);
      default:
        _numberEnd();
    }
  }

  String string() {
    if (peek() != 0x22) throw FormatException('expected a string', null, pos);
    final start = pos;
    final escaped = _stringEnd();
    if (escaped) {
      return jsonDecode(utf8.decode(Uint8List.sublistView(bytes, start, pos)))
          as String;
    }
    return utf8.decode(Uint8List.sublistView(bytes, start + 1, pos - 1));
  }

  num number() {
    skipSpace();
    final start = pos;
    _numberEnd();
    final text = String.fromCharCodes(Uint8List.sublistView(bytes, start, pos));
    final isInt = !text.contains(RegExp('[.eE]'));
    final n = isInt ? int.tryParse(text) : double.tryParse(text);
    if (n == null) throw FormatException('bad number "$text"', null, start);
    return n;
  }

  bool _stringEnd() {
    final b = bytes;
    var i = pos + 1;
    var escaped = false;
    while (i < b.length) {
      final c = b[i];
      if (c == 0x22) {
        pos = i + 1;
        return escaped;
      }
      if (c == 0x5C) {
        escaped = true;
        i += 2;
        continue;
      }
      if (c < 0x20) break;
      i++;
    }
    throw FormatException('unterminated string', null, pos);
  }

  void _numberEnd() {
    final b = bytes;
    final start = pos;
    while (pos < b.length) {
      final c = b[pos];
      final ok =
          (c >= 0x30 && c <= 0x39) ||
          c == 0x2D ||
          c == 0x2B ||
          c == 0x2E ||
          c == 0x65 ||
          c == 0x45;
      if (!ok) break;
      pos++;
    }
    if (pos == start) throw FormatException('unexpected character', null, pos);
  }

  void _literal(String word) {
    for (var i = 0; i < word.length; i++) {
      if (pos + i >= bytes.length || bytes[pos + i] != word.codeUnitAt(i)) {
        throw FormatException('expected $word', null, pos);
      }
    }
    pos += word.length;
  }
}
