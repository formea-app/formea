import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/gestures.dart' as fg;
import 'package:flutter/widgets.dart' show Matrix4;
import 'package:flutter_test/flutter_test.dart';

import 'canvas_rig.dart';

ByteData _message(int touch, List<List<num>> samples) {
  final d = ByteData(16 + 48 * samples.length)
    ..setInt64(0, touch, Endian.host)
    ..setInt64(8, samples.length, Endian.host);
  for (final (i, s) in samples.indexed) {
    d.setInt64(16 + 48 * i, s[0].toInt(), Endian.host);
    for (var k = 1; k < 6; k++) {
      d.setFloat64(16 + 48 * i + 8 * k, s[k].toDouble(), Endian.host);
    }
  }
  return d;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const touch = 0x0f00000123456780;

  test('take gives what was measured up to the event, once', () {
    final t = TouchSamples()
      ..addMessage(
        _message(touch, [
          [1000, 1, 2, 0.1, 1, 0],
          [5000, 3, 4, 0.2, 1, 0],
          [9000, 5, 6, 0.3, 1, 0],
        ]),
      );
    expect(t.take(99, 9000), isEmpty);
    expect([for (final s in t.take(touch, 5000)) s.x], [1, 3]);
    expect([for (final s in t.take(touch, 9000)) s.pressure], [0.3]);
    expect(t.take(touch, 99999), isEmpty);
  });

  test('a cut message and an unread touch do no harm', () {
    final whole = _message(touch, [
      [1, 1, 1, 1, 1, 1],
    ]);
    final t = TouchSamples()..addMessage(ByteData.sublistView(whole, 0, 40));
    expect(t.take(touch, 10), isEmpty);
    for (var i = 0; i < 1000; i++) {
      t.add(i % 40, (
        timeUs: i,
        x: 0,
        y: 0,
        pressure: 1,
        altitude: 0,
        azimuth: 0,
      ));
    }
    expect(t.take(39, 5000).length, lessThanOrEqualTo(256));
  });

  test('the bridge joins the samples to their event, in local pixels', () {
    final t = TouchSamples();
    final c = newController();
    addTearDown(c.dispose);
    final bridge = InputBridge(c, touchSamples: t);
    t.addMessage(
      _message(touch, [
        [4000, 110, 60, 0.25, 1.2, 0.5],
        [8000, 120, 70, 0.5, 1.2, 0.5],
      ]),
    );
    final move = const fg.PointerMoveEvent(
      device: touch,
      pointer: 3,
      kind: fg.PointerDeviceKind.stylus,
      timeStamp: Duration(microseconds: 8000),
      position: Offset(120, 70),
      pressure: 0.5,
      pressureMin: 0,
    ).transformed(Matrix4.translationValues(-100, -50, 0));
    final input = bridge.toPointerInput(move)!;
    expect(
      [for (final s in input.samples) s.position],
      const [Vec2(10, 10), Vec2(20, 20)],
    );
    expect([for (final s in input.samples) s.timeMs], [4, 8]);
    expect(input.samples.first.pressure, 0.25);
    expect(input.samples.last.position, input.position);
    expect(bridge.toPointerInput(move)!.samples, isEmpty);
  });
}
