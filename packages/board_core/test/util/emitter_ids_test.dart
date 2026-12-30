import 'dart:math';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

void main() {
  group('Emitter', () {
    test('notifies in order; removers are idempotent', () {
      final e = Emitter<int>();
      final log = <String>[];
      final offA = e.listen((v) => log.add('a$v'));
      e.listen((v) => log.add('b$v'));
      expect(e.hasListeners, isTrue);
      e.emit(1);
      offA();
      offA();
      e.emit(2);
      expect(log, ['a1', 'b1', 'b2']);
    });

    test('listeners may unsubscribe while notified', () {
      final e = Emitter<int>();
      final log = <String>[];
      late void Function() offB;
      e.listen((v) {
        log.add('a');
        offB();
      });
      offB = e.listen((v) => log.add('b'));
      void Function()? offSelf;
      offSelf = e.listen((v) {
        log.add('c');
        offSelf!();
      });
      e.emit(0);
      e.emit(0);
      expect(log, ['a', 'c', 'a']);
    });

    test('a throwing listener does not starve the others', () {
      final e = Emitter<int>();
      var reached = false;
      e.listen((_) => throw StateError('boom'));
      e.listen((_) => reached = true);
      expect(() => e.emit(0), throwsStateError);
      expect(reached, isTrue);
    });

    test('dispose', () {
      final e = Emitter<void>();
      var calls = 0;
      e.listen((_) => calls++);
      e.dispose();
      e.emit(null);
      expect(calls, 0);
      expect(e.hasListeners, isFalse);
      expect(() => e.listen((_) {}), throwsStateError);
    });
  });

  group('ids', () {
    test('RandomIdGenerator: 16 chars from 0-9A-Za-z, seedable', () {
      final g = RandomIdGenerator(Random(1));
      final ids = {for (var i = 0; i < 1000; i++) g.next()};
      expect(ids, hasLength(1000));
      for (final id in ids) {
        expect(id.value, matches(RegExp(r'^[0-9A-Za-z]{16}$')));
        expect(NodeId.isValid(id.value), isTrue);
      }
      expect(
        RandomIdGenerator(Random(5)).next(),
        RandomIdGenerator(Random(5)).next(),
      );
      expect(RandomIdGenerator().next().value, hasLength(16));
    });

    test('NodeId validity and the root', () {
      expect(NodeId.root.value, 'root');
      expect(NodeId.isValid('a_b-C9'), isTrue);
      expect(NodeId.isValid(''), isFalse);
      expect(NodeId.isValid('a b'), isFalse);
      expect(NodeId.isValid('x' * 64), isTrue);
      expect(NodeId.isValid('x' * 65), isFalse);
      expect(SequentialIdGenerator(prefix: 't').next(), const NodeId('t1'));
    });
  });
}
