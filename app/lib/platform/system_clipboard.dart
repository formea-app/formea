library;

import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter/services.dart';

final class ClipboardWrite {
  const ClipboardWrite({required this.payload, this.plainText = '', this.png});

  final ClipboardPayload payload;

  final String plainText;

  final Future<Uint8List?> Function()? png;
}

abstract interface class SystemClipboard {
  Future<OutsideContent> read();

  Future<void> write(ClipboardWrite data);

  Emitter<OutsideContent> get pasted;

  bool get writesImages;
}

final class TextClipboard implements SystemClipboard {
  TextClipboard();

  final Emitter<OutsideContent> _pasted = Emitter<OutsideContent>();

  @override
  Future<OutsideContent> read() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) return OutsideContent(items: const []);
    return OutsideContent.plainText(text);
  }

  @override
  Future<void> write(ClipboardWrite data) =>
      Clipboard.setData(ClipboardData(text: data.payload.toJsonString()));

  @override
  Emitter<OutsideContent> get pasted => _pasted;

  @override
  bool get writesImages => false;
}

final class MemoryClipboard implements SystemClipboard {
  MemoryClipboard();

  OutsideContent content = OutsideContent(items: const []);

  ClipboardWrite? lastWrite;

  final Emitter<OutsideContent> _pasted = Emitter<OutsideContent>();

  int reads = 0;

  @override
  Future<OutsideContent> read() async {
    reads++;
    return content;
  }

  @override
  Future<void> write(ClipboardWrite data) async {
    lastWrite = data;
    final png = data.png == null ? null : await data.png!();
    content = OutsideContent(
      items: [
        OutsideItem(
          forms: {
            OutsideContent.ownType: Uint8List.fromList(
              utf8.encode(data.payload.toJsonString()),
            ),
            'image/png': ?png,
            if (data.plainText.isNotEmpty)
              'text/plain': Uint8List.fromList(utf8.encode(data.plainText)),
          },
        ),
      ],
    );
  }

  void setText(String text) => content = OutsideContent.plainText(text);

  void setImage(Uint8List bytes, {String type = 'image/png'}) =>
      content = OutsideContent(
        items: [
          OutsideItem(forms: {type: bytes}),
        ],
      );

  @override
  Emitter<OutsideContent> get pasted => _pasted;

  @override
  bool get writesImages => true;
}
