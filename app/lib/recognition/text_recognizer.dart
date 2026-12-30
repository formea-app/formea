library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@immutable
final class RecognizedLine {
  const RecognizedLine({
    required this.text,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.confidence = 1,
  });

  final String text;

  final double left;

  final double top;

  final double width;

  final double height;

  final double confidence;

  static RecognizedLine? tryParse(Object? value) {
    if (value is! Map) return null;
    final text = value['text'];
    if (text is! String || text.trim().isEmpty) return null;
    double n(String key, [double fallback = 0]) => switch (value[key]) {
      final num v when v.isFinite => v.toDouble(),
      _ => fallback,
    };
    return RecognizedLine(
      text: text.trim(),
      left: n('x'),
      top: n('y'),
      width: n('w'),
      height: n('h'),
      confidence: n('confidence', 1),
    );
  }
}

String readingOrderText(List<RecognizedLine> lines) {
  final sorted = [...lines]..sort((a, b) => a.top.compareTo(b.top));
  final rows = <List<RecognizedLine>>[];
  for (final line in sorted) {
    final row = rows.isEmpty ? null : rows.last;
    if (row != null && line.top < row.first.top + row.first.height / 2) {
      row.add(line);
    } else {
      rows.add([line]);
    }
  }
  return [
    for (final row in rows)
      (row..sort((a, b) => a.left.compareTo(b.left)))
          .map((l) => l.text)
          .join('  '),
  ].join('\n');
}

abstract interface class TextRecognizer {
  bool get isAvailable;

  Future<List<RecognizedLine>?> recognize(
    Uint8List png, {
    List<String> languages = const [],
    bool background = false,
  });
}

final class NoTextRecognizer implements TextRecognizer {
  const NoTextRecognizer();

  @override
  bool get isAvailable => false;

  @override
  Future<List<RecognizedLine>?> recognize(
    Uint8List png, {
    List<String> languages = const [],
    bool background = false,
  }) async => null;
}

final class ChannelTextRecognizer implements TextRecognizer {
  const ChannelTextRecognizer();

  static const MethodChannel _channel = MethodChannel('board/text_recognition');

  @override
  bool get isAvailable => true;

  @override
  Future<List<RecognizedLine>?> recognize(
    Uint8List png, {
    List<String> languages = const [],
    bool background = false,
  }) async {
    try {
      final result = await _channel.invokeMethod<List<Object?>>('recognize', {
        'png': png,
        'languages': languages,
        'background': background,
      });
      if (result == null) return null;
      return [for (final entry in result) ?RecognizedLine.tryParse(entry)];
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}

TextRecognizer platformTextRecognizer() =>
    !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)
    ? const ChannelTextRecognizer()
    : const NoTextRecognizer();
