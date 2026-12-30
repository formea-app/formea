library;

import 'dart:typed_data';

import '../outside_content.dart';
import '../own_payload.dart';
import '../plan_builder.dart';
import '../text_forms.dart';

const String plainTextType = 'text/plain';

const String htmlType = 'text/html';

const String uriListType = 'text/uri-list';

const String svgType = 'image/svg+xml';

const int headLength = 4096;

final class ItemView {
  ItemView(this.item, this.index, {this.noticesBefore = 0});

  final OutsideItem item;

  final int index;

  final int noticesBefore;

  PlainText? _plain;
  bool _plainRead = false;
  String? _head;
  bool _headRead = false;
  PayloadRead? _plainPayload;

  PlainText? get plainText {
    if (!_plainRead) {
      _plainRead = true;
      final bytes = item.form(plainTextType);
      _plain = bytes == null ? null : readPlainText(bytes);
    }
    return _plain;
  }

  String? get plainHead {
    if (!_headRead) {
      _headRead = true;
      final bytes = item.form(plainTextType);
      if (bytes != null) {
        final text = decodeUtf8Prefix(bytes, headLength * 4);
        _head = text.length > headLength ? text.substring(0, headLength) : text;
      }
    }
    return _head;
  }

  PayloadRead get plainPayload =>
      _plainPayload ??= switch (item.form(plainTextType)) {
        final Uint8List bytes => readPayloadBytes(bytes),
        null => const NotPayload(),
      };

  Uint8List? form(String type) => item.form(type);

  String get label =>
      item.fileName ??
      (item.forms.isEmpty
          ? ''
          : OutsideItem.mediaTypeOf(item.forms.keys.first));
}

abstract base class OutsideRule {
  const OutsideRule();

  int get number;

  bool get isActive => true;

  bool recognises(ItemView item);

  bool apply(ItemView item, PlanBuilder builder);
}
