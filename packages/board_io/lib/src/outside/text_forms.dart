library;

import 'dart:convert';
import 'dart:typed_data';

import 'outside_limits.dart';

const int _maxUtf8Bytes = 4;

String decodeUtf8Prefix(Uint8List bytes, int maxBytes) {
  var start = 0;
  if (bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF) {
    start = 3;
  }
  final end = bytes.length - start > maxBytes ? start + maxBytes : bytes.length;
  return const Utf8Decoder(allowMalformed: true).convert(bytes, start, end);
}

typedef PlainText = ({String text, bool truncated});

final RegExp _controls = RegExp('[\u0000-\u0008\u000B-\u001F\u007F]');

PlainText readPlainText(Uint8List bytes) {
  const limit = OutsideLimits.maxTextLength;
  final raw = decodeUtf8Prefix(bytes, (limit + 1) * _maxUtf8Bytes);
  var text = raw
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll(_controls, '');
  if (text.endsWith('\n')) text = text.substring(0, text.length - 1);
  final runes = text.runes;
  if (runes.length <= limit) return (text: text, truncated: false);
  return (text: String.fromCharCodes(runes.take(limit)), truncated: true);
}

bool isBlank(String text) => text.trim().isEmpty;
