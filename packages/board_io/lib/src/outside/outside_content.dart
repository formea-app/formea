library;

import 'dart:convert';
import 'dart:typed_data';

enum OutsideOrigin { clipboard, drop }

final class OutsideItem {
  OutsideItem({required Map<String, Uint8List> forms, this.fileName})
    : forms = Map.unmodifiable(forms);

  factory OutsideItem.text(String text) =>
      OutsideItem(forms: {'text/plain': Uint8List.fromList(utf8.encode(text))});

  final Map<String, Uint8List> forms;

  final String? fileName;

  Uint8List? form(String type) {
    final exact = forms[type];
    if (exact != null) return exact;
    for (final e in forms.entries) {
      if (mediaTypeOf(e.key) == type) return e.value;
    }
    return null;
  }

  bool has(String type) => form(type) != null;

  String? get extension {
    final file = _file;
    if (file == null) return null;
    final dot = file.lastIndexOf('.');
    if (dot <= 0 || dot == file.length - 1) return null;
    return file.substring(dot + 1).toLowerCase();
  }

  String? get baseName {
    final file = _file;
    if (file == null) return null;
    final dot = file.lastIndexOf('.');
    final base = (dot <= 0 ? file : file.substring(0, dot)).trim();
    return base.isEmpty ? null : base;
  }

  String? get _file {
    final name = fileName;
    if (name == null) return null;
    return name.substring(name.lastIndexOf(RegExp(r'[/\\]')) + 1);
  }

  static String mediaTypeOf(String type) {
    final semicolon = type.indexOf(';');
    return (semicolon < 0 ? type : type.substring(0, semicolon))
        .trim()
        .toLowerCase();
  }

  @override
  String toString() =>
      'OutsideItem(${forms.keys.join(', ')}'
      '${fileName == null ? '' : ', file $fileName'})';
}

final class OutsideContent {
  OutsideContent({
    required List<OutsideItem> items,
    this.origin = OutsideOrigin.clipboard,
  }) : items = List.unmodifiable(items);

  factory OutsideContent.plainText(String text) =>
      OutsideContent(items: [OutsideItem.text(text)]);

  static const String ownType = 'application/x-board-clipboard+json';

  final List<OutsideItem> items;

  final OutsideOrigin origin;

  @override
  String toString() => 'OutsideContent(${origin.name}, $items)';
}
