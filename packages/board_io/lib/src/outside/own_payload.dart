library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:html/parser.dart' as html;

import '../container/board_file.dart';
import '../container/deflate.dart';
import 'node_json.dart';
import 'outside_limits.dart';
import 'text_forms.dart';

const String payloadMarker = 'boardClipboard';

const int payloadVersion = 1;

const String payloadAttribute = 'data-board';

final class OwnPayload {
  const OwnPayload({required this.nodes, required this.assets});

  final List<Json> nodes;

  final List<String> assets;
}

sealed class PayloadRead {
  const PayloadRead();
}

final class NotPayload extends PayloadRead {
  const NotPayload();
}

final class NewerPayload extends PayloadRead {
  const NewerPayload();
}

final class ReadPayload extends PayloadRead {
  const ReadPayload(this.payload);

  final OwnPayload payload;
}

PayloadRead readPayloadText(String text) {
  final trimmed = text.trimLeft();
  if (!trimmed.startsWith('{') || !trimmed.contains(payloadMarker)) {
    return const NotPayload();
  }
  final Object? json;
  try {
    json = jsonDecode(trimmed);
  } on FormatException {
    return const NotPayload();
  }
  if (json is! Map<String, Object?>) return const NotPayload();
  final version = json[payloadMarker];
  if (version is! num || !version.isFinite) return const NotPayload();
  if (version.toInt() > payloadVersion) return const NewerPayload();
  if (version.toInt() != payloadVersion) return const NotPayload();
  final nodes = json['nodes'];
  if (nodes is! List<Object?>) return const NotPayload();
  final assets = json['assets'];
  return ReadPayload(
    OwnPayload(
      nodes: cleanNodeList(nodes),
      assets: [
        if (assets is List<Object?>)
          for (final a in assets)
            if (a is String && isAssetId(a)) a,
      ],
    ),
  );
}

PayloadRead readPayloadBytes(Uint8List bytes) {
  if (bytes.length > OutsideLimits.maxPasteBytes) return const NotPayload();
  return readPayloadText(decodeUtf8Prefix(bytes, bytes.length));
}

PayloadRead readPayloadFromHtml(Uint8List bytes) {
  if (bytes.length > OutsideLimits.maxPasteBytes ||
      !_containsAscii(bytes, payloadAttribute)) {
    return const NotPayload();
  }
  final String? value;
  try {
    value = html
        .parse(decodeUtf8Prefix(bytes, bytes.length))
        .querySelector('[$payloadAttribute]')
        ?.attributes[payloadAttribute];
  } on Object {
    return const NotPayload();
  }
  if (value == null) return const NotPayload();
  final Uint8List compressed;
  try {
    compressed = base64.decode(
      base64.normalize(value.replaceAll(RegExp(r'\s+'), '')),
    );
  } on FormatException {
    return const NotPayload();
  }
  final json = gunzipBounded(compressed, OutsideLimits.maxEmbeddedPayloadBytes);
  return json == null ? const NotPayload() : readPayloadBytes(json);
}

bool _containsAscii(Uint8List bytes, String needle) {
  final n = needle.codeUnits;
  final first = n.first;
  outer:
  for (var i = 0; i <= bytes.length - n.length; i++) {
    if (bytes[i] != first) continue;
    for (var j = 1; j < n.length; j++) {
      if (bytes[i + j] != n[j]) continue outer;
    }
    return true;
  }
  return false;
}

const int _gzipFlagHeaderCrc = 0x02;
const int _gzipFlagExtra = 0x04;
const int _gzipFlagName = 0x08;
const int _gzipFlagComment = 0x10;

Uint8List? gunzipBounded(Uint8List data, int maxOutput) {
  if (data.length < 18 ||
      data[0] != 0x1F ||
      data[1] != 0x8B ||
      data[2] != 0x08) {
    return null;
  }
  final flags = data[3];
  var offset = 10;
  if (flags & _gzipFlagExtra != 0) {
    if (offset + 2 > data.length) return null;
    offset += 2 + (data[offset] | data[offset + 1] << 8);
  }
  for (final flag in const [_gzipFlagName, _gzipFlagComment]) {
    if (flags & flag == 0) continue;
    while (offset < data.length && data[offset] != 0) {
      offset++;
    }
    offset++;
  }
  if (flags & _gzipFlagHeaderCrc != 0) offset += 2;
  if (offset > data.length - 8) return null;
  final Uint8List out;
  try {
    out = inflateRaw(
      Uint8List.sublistView(data, offset, data.length - 8),
      maxOutput: maxOutput,
    );
  } on InflateException {
    return null;
  }
  final end = data.length - 4;
  final size =
      data[end] |
      data[end + 1] << 8 |
      data[end + 2] << 16 |
      data[end + 3] << 24;
  return size == out.length & 0xFFFFFFFF ? out : null;
}
