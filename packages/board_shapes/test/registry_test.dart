import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

ShapeDef _def(String id) =>
    CustomShapeDef(id: id, name: id, builder: (c) => rectGeometry(c.w, c.h));

ShapeLibrary _lib(String id, List<ShapeDef> shapes) =>
    ShapeLibrary(id: id, name: id, group: 'Cloud', shapes: shapes);

void main() {
  group('MapShapeRegistry', () {
    test('resolves listed ids and falls back for unknown ones', () {
      final a = _def('pack.a');
      final r = MapShapeRegistry(
        libraries: [
          _lib('pack', [a]),
        ],
      );
      expect(r.resolve('pack.a'), same(a));
      expect(r.has('pack.a'), isTrue);
      expect(r.has('pack.zzz'), isFalse);
      expect(r.resolve('pack.zzz'), same(r.fallback));
      expect(r.resolve(''), same(r.fallback));
      expect(r.resolve('no dots at all'), same(r.fallback));
      expect(r.fallback.id, 'basic.rect');
    });

    test('addLibrary appends, fires changed and makes ids resolve', () {
      final r = MapShapeRegistry();
      var fired = 0;
      r.changed.listen((_) => fired++);
      final a = _def('pack.a');
      expect(r.resolve('pack.a'), same(r.fallback));
      r.addLibrary(_lib('pack', [a]));
      expect(fired, 1);
      expect(r.resolve('pack.a'), same(a));
      expect(r.libraries.map((l) => l.id), ['pack']);
    });

    test('adding a library with an existing id replaces it in place', () {
      final r = MapShapeRegistry(
        libraries: [
          _lib('one', [_def('one.a')]),
          _lib('two', [_def('two.a')]),
        ],
      );
      final b = _def('one.b');
      r.addLibrary(_lib('one', [b]));
      expect(r.libraries.map((l) => l.id), ['one', 'two']);
      expect(r.has('one.a'), isFalse);
      expect(r.resolve('one.b'), same(b));
    });

    test('removeLibrary drops its ids and resolver; recovers on re-add', () {
      final a = _def('pack.a');
      final legacy = _def('pack.new');
      final r = MapShapeRegistry(libraries: StandardShapes.libraries);
      var fired = 0;
      r.changed.listen((_) => fired++);
      r.addLibrary(
        _lib('pack', [a, legacy]),
        resolver: (id) => id == 'pack.old' ? legacy : null,
      );
      expect(r.resolve('pack.old'), same(legacy));
      expect(r.removeLibrary('pack'), isTrue);
      expect(fired, 2);
      expect(r.resolve('pack.a'), same(r.fallback));
      expect(r.resolve('pack.old'), same(r.fallback));
      expect(r.has('pack.old'), isFalse);
      expect(r.removeLibrary('pack'), isFalse);
      expect(fired, 2, reason: 'removing nothing does not fire');
      r.addLibrary(_lib('pack', [a]));
      expect(r.resolve('pack.a'), same(a));
    });

    test('listed ids win over resolvers, and earlier libraries win', () {
      final first = _def('x.a');
      final second = _def('x.a');
      final viaResolver = _def('x.b');
      final r = MapShapeRegistry(
        libraries: [
          _lib('x', [first]),
        ],
      );
      r.addLibrary(_lib('y', [second]), resolver: (_) => viaResolver);
      expect(r.resolve('x.a'), same(first));
      expect(r.resolve('x.b'), same(viaResolver));
      expect(r.resolve('anything.else'), same(viaResolver));
    });

    test('a throwing resolver is treated as not knowing the id', () {
      final r = MapShapeRegistry();
      r.addLibrary(
        _lib('bad', const []),
        resolver: (_) => throw StateError('x'),
      );
      expect(r.resolve('bad.a'), same(r.fallback));
      expect(r.has('bad.a'), isFalse);
    });

    test('libraries and shapes are exposed in display order', () {
      final r = StandardShapes.registry();
      expect(r.libraries.map((l) => l.id), [
        'basic',
        'note',
        'flow',
        'uml',
        'er',
        'net',
        'c4',
        'bpmn',
        'ui',
        'elec',
        'logic',
        'pid',
        'plan',
      ]);
      expect(r.shapes.first.id, 'basic.rect');
      expect(
        () => (r.libraries as List).add(r.libraries.first),
        throwsA(anything),
      );
      expect(r.library('net')?.name, 'Network and infrastructure');
      expect(r.library('aws'), isNull);
    });

    test('an id of an absent library resolves to its stand-in', () {
      final r = StandardShapes.registry();
      final lambda = r.resolve('aws.lambda');
      expect(lambda.id, 'aws.lambda');
      expect(lambda.name, 'Lambda');
      expect(r.has('aws.lambda'), isFalse);
      expect(r.resolve('aws.lambda'), same(lambda), reason: 'cached');
      expect(r.libraries.map((l) => l.id), isNot(contains('aws')));

      for (final id in ['', 'nothing', '.x', 'aws.', 'flow.zzz', 'a.b.c']) {
        expect(r.resolve(id), same(r.fallback), reason: '"$id"');
      }

      final real = _def('aws.lambda');
      r.addLibrary(_lib('aws', [real]));
      expect(r.resolve('aws.lambda'), same(real));
      expect(r.resolve('aws.ec2'), same(r.fallback));
      r.removeLibrary('aws');
      expect(r.resolve('aws.lambda').name, 'Lambda');
    });

    test('each standard registry is independent', () {
      final a = StandardShapes.registry();
      final b = StandardShapes.registry();
      a.removeLibrary('net');
      expect(a.has('net.server'), isFalse);
      expect(b.has('net.server'), isTrue);
    });

    test('dispose silences changed but lookups keep working', () {
      final r = StandardShapes.registry();
      r.dispose();
      expect(r.resolve('flow.decision').id, 'flow.decision');
      expect(() => r.changed.listen((_) {}), throwsStateError);
    });
  });
}
