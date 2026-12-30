library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const MethodChannel openedFilesChannel = MethodChannel('formea/opened_files');

final class OpenedFile {
  const OpenedFile({required this.name, this.bytes, this.path});

  final String name;

  final Uint8List? bytes;

  final String? path;
}

void Function() openedFiles(Future<bool> Function(OpenedFile file) open) {
  if (kIsWeb) return () {};
  openedFilesChannel.setMethodCallHandler((call) async {
    if (call.method != 'open') throw MissingPluginException();
    final args = call.arguments;
    if (args is! Map) return false;
    final name = args['name'], bytes = args['bytes'], path = args['path'];
    return open(
      OpenedFile(
        name: name is String ? name : '',
        bytes: bytes is Uint8List ? bytes : null,
        path: path is String ? path : null,
      ),
    );
  });
  unawaited(_ready());
  return () => openedFilesChannel.setMethodCallHandler(null);
}

Future<void> _ready() async {
  try {
    await openedFilesChannel.invokeMethod<void>('ready');
  } on MissingPluginException {}
}
