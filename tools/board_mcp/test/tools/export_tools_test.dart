import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:test/test.dart';

import '../support/harness.dart';

void main() {
  group('export_document', () {
    test('saves SVG on request and never replaces a file unasked', () async {
      final h = Harness();
      final path = await h.create('Board');
      await h.call('add_shapes', {
        'path': path,
        'shapes': [
          {'text': 'Hello'},
        ],
      });
      final out = await h.call('export_document', {
        'path': path,
        'format': 'svg',
        'output': 'out/board.svg',
      });
      expect(out['saved'], 'out/board.svg');
      expect(h.file('out/board.svg').readAsStringSync(), contains('Hello'));
      expect(
        await h.refusal('export_document', {
          'path': path,
          'format': 'svg',
          'output': 'out/board.svg',
        }),
        contains('overwrite'),
      );
      await h.call('export_document', {
        'path': path,
        'format': 'svg',
        'output': 'out/board.svg',
        'overwrite': true,
      });
    });

    test('a saved SVG holds only the drawing', () async {
      final h = Harness();
      final path = await h.create('Board');
      await h.call('add_shapes', {
        'path': path,
        'shapes': [
          {'text': 'Hello'},
        ],
      });
      final out = await h.call('export_document', {
        'path': path,
        'format': 'svg',
        'output': 'board.svg',
      });
      final saved = h.file('board.svg');
      expect(documentInPicture(saved.readAsBytesSync()), isNull);
      expect(saved.readAsStringSync(), out['svg']);
    });

    test('with "editable" it opens again as a document; the text returned is '
        'only the drawing', () async {
      final h = Harness();
      final path = await h.create('Board');
      await h.call('add_shapes', {
        'path': path,
        'shapes': [
          {'text': 'Hello'},
        ],
      });
      final out = await h.call('export_document', {
        'path': path,
        'format': 'svg',
        'output': 'board.svg',
        'editable': true,
      });
      expect(out['svg'], isNot(contains('formea:document')));
      final inside = documentInPicture(h.file('board.svg').readAsBytesSync());
      final document = inside!.document;
      expect(
        [
          for (final n in document.descendantsOf(document.pages.single.id))
            if (n is ShapeNode) n.text.plainText,
        ],
        ['Hello'],
      );
    });

    test('an export cannot be aimed at a document or another type', () async {
      final h = Harness();
      final path = await h.create('Board');
      final bytes = h.file(path).readAsBytesSync();
      for (final output in [path, 'x.pdf', 'x.sh', '../x.svg', '/tmp/x.svg']) {
        await h.refusal('export_document', {
          'path': path,
          'format': 'svg',
          'output': output,
          'overwrite': true,
        });
      }
      await h.refusal('export_document', {'path': path, 'format': 'png'});
      expect(h.file(path).readAsBytesSync(), bytes);
    });

    test('a PDF of one notebook page has one page', () async {
      final h = Harness();
      final path = await h.create('Book', kind: 'notebook');
      await h.call('add_page', {'path': path});
      final all = await h.call('export_document', {
        'path': path,
        'format': 'pdf',
      });
      expect(all['pages'], 2);
      final one = await h.call('export_document', {
        'path': path,
        'format': 'pdf',
        'page': 2,
        'output': 'second.pdf',
      });
      expect(one['pages'], 1);
      expect(one['bytes']! as int, lessThan(all['bytes']! as int));
    });

    test('a PDF warns about text its typefaces cannot show', () async {
      final h = Harness();
      final path = await h.create('Board');
      await h.call('add_shapes', {
        'path': path,
        'shapes': [
          {'text': 'café y ñandú'},
        ],
      });
      final latin = await h.call('export_document', {
        'path': path,
        'format': 'pdf',
      });
      expect(latin.containsKey('warning'), isFalse);
      await h.call('add_shapes', {
        'path': path,
        'shapes': [
          {'text': '日本語'},
        ],
      });
      final wide = await h.call('export_document', {
        'path': path,
        'format': 'pdf',
        'overwrite': true,
      });
      expect(wide['warning'], contains('Latin-1'));
    });
  });
}
