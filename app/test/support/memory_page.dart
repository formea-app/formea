import 'dart:async';

import 'package:board_app/platform/page_session.dart';

final class MemoryPage implements PageSession {
  MemoryPage(String address) : location = Uri.parse(address);

  @override
  Uri location;

  final Map<String, String> kept = {};

  final List<Uri> left = [];

  final StreamController<void> _restored = StreamController<void>.broadcast();

  void comeBack() => _restored.add(null);

  @override
  String? read(String key) => kept[key];

  @override
  void write(String key, String? value) =>
      value == null ? kept.remove(key) : kept[key] = value;

  @override
  void replaceAddress(Uri to) => location = location.resolveUri(to);

  @override
  void leaveTo(Uri to) => left.add(to);

  @override
  Stream<void> get restored => _restored.stream;
}
