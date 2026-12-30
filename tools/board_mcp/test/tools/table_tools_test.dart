import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:test/test.dart';

import '../support/harness.dart';

void main() {
  group('add_table', () {
    test('cells are real shapes on a grid without gaps, grouped', () async {
      final h = Harness();
      final path = await h.create('Board');
      final out = await h.call('add_table', {
        'path': path,
        'x': 100,
        'y': 200,
        'rows': [
          ['Plan', 'Price', 'Documents'],
          ['Free', '0', 'Unlimited, kept on the device'],
          ['Plus', '39.99 a year'],
        ],
      });
      expect(out['rows'], 3);
      expect(out['columns'], 3);
      final cells = (out['cells']! as List).cast<List<Object?>>();
      expect(cells, hasLength(3));
      expect(cells.every((r) => r.length == 3), isTrue);
      expect(out['undoSteps'], 2);

      final byId = {for (final n in await h.nodes(path)) n['id']: n};
      Map<String, Object?> cell(int r, int c) => byId[cells[r][c]]!;
      num v(int r, int c, String k) => cell(r, c)[k]! as num;

      expect(v(0, 0, 'x'), 100);
      expect(v(0, 0, 'y'), 200);
      for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 3; c++) {
          expect(cell(r, c)['shape'], 'basic.rect');
          expect(cell(r, c)['group'], out['table']);
          expect(v(r, c, 'x'), v(0, c, 'x'));
          expect(v(r, c, 'w'), v(0, c, 'w'));
          expect(v(r, c, 'y'), v(r, 0, 'y'));
          expect(v(r, c, 'h'), v(r, 0, 'h'));
          if (c < 2) expect(v(r, c + 1, 'x'), v(r, c, 'x') + v(r, c, 'w'));
          if (r < 2) expect(v(r + 1, c, 'y'), v(r, c, 'y') + v(r, c, 'h'));
        }
      }
      expect(cell(1, 2)['text'], 'Unlimited, kept on the device');
      expect(cell(2, 2).containsKey('text'), isFalse);
      expect(v(0, 2, 'w'), greaterThan(v(0, 1, 'w')));

      final doc = BoardCodec.decode(h.file(path).readAsBytesSync()).document;
      ShapeNode shape(Object? id) =>
          doc.node(NodeId(id! as String))! as ShapeNode;
      expect(shape(cells[0][0]).props[K.bold], isTrue);
      expect(shape(cells[1][0]).props[K.bold], isNull);
      expect(doc.node(NodeId(out['table']! as String)), isA<GroupNode>());

      final check = await h.call('check_layout', {'path': path});
      expect(check['ok'], isTrue, reason: '$check');

      expect((await h.call('undo'))['undid'], 'add_table');
      expect(await h.nodes(path), isEmpty);
    });

    test('long text wraps inside a column of bounded width', () async {
      final h = Harness();
      final path = await h.create('Board');
      final long = List.filled(30, 'word').join(' ');
      final out = await h.call('add_table', {
        'path': path,
        'header': false,
        'rows': [
          [long, 'a'],
          ['b', 'c'],
        ],
      });
      final cells = (out['cells']! as List).cast<List<Object?>>();
      final byId = {for (final n in await h.nodes(path)) n['id']: n};
      expect(byId[cells[0][0]]!['w'], 280);
      expect(
        byId[cells[0][0]]!['h']! as num,
        greaterThan(byId[cells[1][0]]!['h']! as num),
      );
      final doc = BoardCodec.decode(h.file(path).readAsBytesSync()).document;
      final first = doc.node(NodeId(cells[0][0]! as String))! as ShapeNode;
      expect(first.props[K.bold], isNull);
      expect((await h.call('check_layout', {'path': path}))['ok'], isTrue);
    });

    test('refuses what is not a bounded grid of texts, writing '
        'nothing', () async {
      final h = Harness();
      final path = await h.create('Board');
      Future<String> refuse(Object? rows, [Map<String, Object?>? more]) =>
          h.refusal('add_table', {'path': path, 'rows': rows, ...?more});

      expect(await refuse(<Object?>[]), contains('at least one row'));
      expect(await refuse(['a']), contains('Row 1'));
      expect(
        await refuse([List.filled(13, 'x')]),
        contains('at most 12 columns'),
      );
      expect(await refuse(List.filled(41, ['x'])), isNotEmpty);
      expect(
        await refuse(List.filled(40, List.filled(6, 'x'))),
        contains('240 cells'),
      );
      expect(
        await refuse([
          ['x' * 401],
        ]),
        contains('longer than 400'),
      );
      expect(
        await refuse([
          [
            {'text': 'x'},
          ],
        ]),
        contains('must be a text'),
      );
      expect(
        await refuse(
          [
            ['a'],
          ],
          {'x': 10},
        ),
        contains('both "x" and "y"'),
      );
      expect(await refuse([<Object?>[], <Object?>[]]), contains('no cell'));
      expect(await h.nodes(path), isEmpty);
    });
  });

  group('add_sticky_notes', () {
    test('many notes land on a regular grid, coloured by name', () async {
      final h = Harness();
      final path = await h.create('Board');
      final out = await h.call('add_sticky_notes', {
        'path': path,
        'columns': 3,
        'x': 0,
        'y': 0,
        'notes': [
          for (var i = 0; i < 7; i++)
            {'text': 'Idea $i', if (i.isOdd) 'color': 'Blue'},
        ],
      });
      final ids = out['ids']! as List;
      expect(ids, hasLength(7));
      expect(out['columns'], 3);
      expect(out['rows'], 3);
      expect(out['undoSteps'], 2);

      final nodes = await h.nodes(path);
      expect(nodes.map((n) => n['shape']).toSet(), {'note.sticky'});
      expect(nodes.map((n) => n['w']).toSet(), hasLength(1));
      expect(nodes.map((n) => n['x']).toSet(), hasLength(3));
      expect(nodes.map((n) => n['y']).toSet(), hasLength(3));
      expect(nodes[3]['x'], nodes[0]['x']);
      expect(nodes[3]['y']! as num, greaterThan(nodes[0]['y']! as num));

      final doc = BoardCodec.decode(h.file(path).readAsBytesSync()).document;
      final fills = [
        for (final id in ids)
          (doc.node(NodeId(id! as String))! as ShapeNode).props[K.fill],
      ];
      expect(fills[0], '#FFE066');
      expect(fills[1], '#8FC7FF');
      expect((await h.call('check_layout', {'path': path}))['ok'], isTrue);

      expect((await h.call('undo'))['undid'], 'add_sticky_notes');
      expect(await h.nodes(path), isEmpty);
    });

    test('without a place or a width it makes a near-square block beside '
        'what is there', () async {
      final h = Harness();
      final path = await h.create('Board');
      await h.call('add_shapes', {
        'path': path,
        'shapes': [
          {'shape': 'basic.rect', 'text': 'Topic', 'x': 0, 'y': 0},
        ],
      });
      final out = await h.call('add_sticky_notes', {
        'path': path,
        'notes': [
          for (var i = 0; i < 9; i++) {'text': 'Note $i'},
        ],
      });
      expect(out['columns'], 3);
      expect(out['rows'], 3);
      final check = await h.call('check_layout', {'path': path});
      expect(check['ok'], isTrue, reason: '$check');
    });

    test('a long note makes every note of the call larger', () async {
      final h = Harness();
      final path = await h.create('Board');
      await h.call('add_sticky_notes', {
        'path': path,
        'notes': [
          {'text': 'Short'},
          {'text': List.filled(40, 'longer').join(' ')},
        ],
      });
      final nodes = await h.nodes(path);
      expect(nodes[0]['w'], nodes[1]['w']);
      expect(nodes[0]['w']! as num, greaterThan(160));
    });

    test('refuses an unknown colour and too many notes', () async {
      final h = Harness();
      final path = await h.create('Board');
      expect(
        await h.refusal('add_sticky_notes', {
          'path': path,
          'notes': [
            {'text': 'a', 'color': 'ultraviolet'},
          ],
        }),
        contains('must be one of yellow'),
      );
      expect(
        await h.refusal('add_sticky_notes', {
          'path': path,
          'notes': [
            for (var i = 0; i < 201; i++) {'text': '$i'},
          ],
        }),
        isNotEmpty,
      );
      expect(await h.nodes(path), isEmpty);
    });
  });
}
