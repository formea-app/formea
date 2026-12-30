library;

import 'dart:math';

extension type const NodeId(String value) implements Object {
  static const NodeId root = NodeId('root');

  static final RegExp _pattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  static bool isValid(String value) => _pattern.hasMatch(value);
}

abstract interface class IdGenerator {
  NodeId next();
}

final class RandomIdGenerator implements IdGenerator {
  RandomIdGenerator([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  static const String _alphabet =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

  @override
  NodeId next() {
    final codes = List<int>.generate(
      16,
      (_) => _alphabet.codeUnitAt(_random.nextInt(_alphabet.length)),
    );
    return NodeId(String.fromCharCodes(codes));
  }
}

final class SequentialIdGenerator implements IdGenerator {
  SequentialIdGenerator({this.prefix = 'n', int start = 0}) : _counter = start;

  final String prefix;
  int _counter;

  @override
  NodeId next() => NodeId('$prefix${++_counter}');
}
