library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter/widgets.dart';
import 'package:super_clipboard/super_clipboard.dart' as sc;
import 'package:super_drag_and_drop/super_drag_and_drop.dart' as sc;

import 'outside_drop_region.dart';
import 'system_clipboard.dart';

const sc.CustomValueFormat<String> ownClipboardFormat =
    sc.CustomValueFormat<String>(
      applicationId: 'io.formea.clipboard',
      onDecode: _decodeOwn,
    );

Future<String?> _decodeOwn(Object source, String platformType) async {
  final value = source is sc.PlatformDataProvider
      ? await source.getData(platformType)
      : source;
  return switch (value) {
    final String text => text,
    final List<int> bytes => utf8.decode(bytes, allowMalformed: true),
    _ => null,
  };
}

final List<(sc.FileFormat, String)> _imageFormats = [
  (sc.Formats.png, 'image/png'),
  (sc.Formats.jpeg, 'image/jpeg'),
  (sc.Formats.gif, 'image/gif'),
  (sc.Formats.webp, 'image/webp'),
  (sc.Formats.svg, 'image/svg+xml'),
];

final List<sc.DataFormat> _dropFormats = [
  ownClipboardFormat,
  sc.Formats.fileUri,
  sc.Formats.htmlText,
  sc.Formats.uri,
  sc.Formats.plainText,
  for (final f in _imageFormats) f.$1,
];

Future<OutsideItem?> _readItem(sc.DataReader r) async {
  final forms = <String, Uint8List>{};
  String? fileName;

  Uint8List utf(String s) => Uint8List.fromList(utf8.encode(s));

  final fileUri = await _value(r, sc.Formats.fileUri);
  if (fileUri != null) {
    final file = await _file(r, null);
    if (file == null) return null;
    fileName = file.$2 ?? fileUri.pathSegments.lastOrNull;
    forms['application/octet-stream'] = file.$1;
    return OutsideItem(forms: forms, fileName: fileName);
  }

  final own = await _value(r, ownClipboardFormat);
  if (own != null) forms[OutsideContent.ownType] = utf(own);
  final html = await _value(r, sc.Formats.htmlText);
  if (html != null) forms['text/html'] = utf(html);
  final link = await _value(r, sc.Formats.uri);
  if (link != null) forms['text/uri-list'] = utf(link.uri.toString());
  final text = await _value(r, sc.Formats.plainText);
  if (text != null) forms['text/plain'] = utf(text);
  for (final (format, type) in _imageFormats) {
    if (forms.containsKey(type) || !r.canProvide(format)) continue;
    final file = await _file(r, format);
    if (file == null) continue;
    forms[type] = file.$1;
    fileName ??= file.$2;
  }
  if (forms.isEmpty) return null;
  return OutsideItem(forms: forms, fileName: fileName);
}

Future<T?> _value<T extends Object>(sc.DataReader r, sc.ValueFormat<T> format) {
  if (!r.canProvide(format)) return Future.value();
  final done = Completer<T?>();
  void finish(T? v) {
    if (!done.isCompleted) done.complete(v);
  }

  final progress = r.getValue<T>(
    format,
    (v) async => finish(v),
    onError: (_) => finish(null),
  );
  if (progress == null) finish(null);
  return done.future;
}

Future<(Uint8List, String?)?> _file(sc.DataReader r, sc.FileFormat? format) {
  final done = Completer<(Uint8List, String?)?>();
  void finish((Uint8List, String?)? v) {
    if (!done.isCompleted) done.complete(v);
  }

  final progress = r.getFile(format, (sc.DataReaderFile file) async {
    try {
      final size = file.fileSize;
      if (size != null && size > OutsideLimits.maxPasteBytes) {
        file.close();
        finish(null);
        return;
      }
      finish((await file.readAll(), file.fileName));
    } catch (_) {
      finish(null);
    }
  }, onError: (_) => finish(null));
  if (progress == null) finish(null);
  return done.future;
}

final class NativeClipboard implements SystemClipboard {
  NativeClipboard._(this._clipboard);

  static SystemClipboard create() {
    try {
      final c = sc.SystemClipboard.instance;
      if (c != null) return NativeClipboard._(c);
    } catch (_) {}
    return TextClipboard();
  }

  final sc.SystemClipboard _clipboard;
  final TextClipboard _fallback = TextClipboard();
  final Emitter<OutsideContent> _pasted = Emitter<OutsideContent>();

  @override
  Future<OutsideContent> read() async {
    try {
      final reader = await _clipboard.read();
      final items = <OutsideItem>[];
      for (final item in reader.items) {
        final read = await _readItem(item);
        if (read != null) items.add(read);
      }
      return OutsideContent(items: items);
    } catch (_) {
      return _fallback.read();
    }
  }

  @override
  Future<void> write(ClipboardWrite data) async {
    try {
      final item = sc.DataWriterItem()
        ..add(ownClipboardFormat(data.payload.toJsonString()));
      final png = data.png == null ? null : await data.png!();
      if (png != null) item.add(sc.Formats.png(png));
      if (data.plainText.isNotEmpty) {
        item.add(sc.Formats.plainText(data.plainText));
      }
      await _clipboard.write([item]);
    } catch (_) {
      await _fallback.write(data);
    }
  }

  @override
  Emitter<OutsideContent> get pasted => _pasted;

  @override
  bool get writesImages => true;
}

final class NativeDropBridge implements DropBridge {
  const NativeDropBridge();

  @override
  Widget wrap({required Widget child, required OutsideDropHandlers handlers}) =>
      sc.DropRegion(
        formats: _dropFormats,
        hitTestBehavior: HitTestBehavior.translucent,
        onDropEnter: (_) => handlers.onEnter(Offset.zero),
        onDropOver: (event) {
          handlers.onMove(event.position.local);
          return event.session.allowedOperations.contains(sc.DropOperation.copy)
              ? sc.DropOperation.copy
              : sc.DropOperation.none;
        },
        onDropLeave: (_) => handlers.onLeave(),
        onPerformDrop: (event) async {
          final items = <OutsideItem>[];
          for (final dropped in event.session.items) {
            final reader = dropped.dataReader;
            if (reader == null) continue;
            final read = await _readItem(reader);
            if (read != null) items.add(read);
          }
          handlers.onDrop(
            event.position.local,
            OutsideContent(items: items, origin: OutsideOrigin.drop),
          );
        },
        child: child,
      );
}
