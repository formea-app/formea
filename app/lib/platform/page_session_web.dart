library;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'page_session.dart';

PageSession? platformPageSession() => _page;

final WebPageSession _page = WebPageSession._();

final class WebPageSession implements PageSession {
  WebPageSession._() {
    web.window.addEventListener(
      'pageshow',
      ((web.Event e) {
        if (e.isA<web.PageTransitionEvent>() &&
            (e as web.PageTransitionEvent).persisted) {
          _restored.add(null);
        }
      }).toJS,
    );
  }

  final Map<String, String> _memory = {};
  final StreamController<void> _restored = StreamController<void>.broadcast();

  @override
  Uri get location => Uri.parse(web.window.location.href);

  @override
  String? read(String key) {
    try {
      return web.window.sessionStorage.getItem(key) ?? _memory[key];
    } on Object {
      return _memory[key];
    }
  }

  @override
  void write(String key, String? value) {
    if (value == null) {
      _memory.remove(key);
    } else {
      _memory[key] = value;
    }
    try {
      if (value == null) {
        web.window.sessionStorage.removeItem(key);
      } else {
        web.window.sessionStorage.setItem(key, value);
        _memory.remove(key);
      }
    } on Object {}
  }

  @override
  void replaceAddress(Uri to) {
    try {
      final history = web.window.history;
      history.replaceState(history.state, '', to.toString());
    } on Object {}
  }

  @override
  void leaveTo(Uri to) => web.window.location.assign(to.toString());

  @override
  Stream<void> get restored => _restored.stream;
}
