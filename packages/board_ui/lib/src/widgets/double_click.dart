library;

import 'package:flutter/foundation.dart';

final class DoubleClick {
  DoubleClick({this.timeout = const Duration(milliseconds: 400)});

  final Duration timeout;

  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  DateTime? _last;

  bool isDouble() {
    final now = clock();
    final last = _last;
    final result = last != null && now.difference(last) < timeout;
    _last = result ? null : now;
    return result;
  }
}
