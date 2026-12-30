import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

List<String> found(String text, String typed) => [
  for (final m in findInText(text, searchQuery(typed)))
    text.substring(m.start, m.end),
];

void main() {
  group('findInText', () {
    test('finds every place, in order, whatever the case', () {
      final m = findInText('Ion, ion and IONIC', searchQuery('ION'));
      expect(m, [(start: 0, end: 3), (start: 5, end: 8), (start: 13, end: 16)]);
    });

    test('accents do not matter, on either side', () {
      expect(found('La circulación menor', 'circulacion'), ['circulación']);
      expect(found('La circulacion menor', 'Circulación'), ['circulacion']);
      expect(found('Übergröße', 'ubergrosse'), ['Übergröße']);
      expect(found('Đường Lê Lợi', 'duong le loi'), ['Đường Lê Lợi']);
      expect(found('İstanbul', 'istanbul'), ['İstanbul']);
    });

    test('an accent written as a mark of its own is part of its letter', () {
      const text = 'cafe\u0301 con leche';
      expect(findInText(text, searchQuery('café')), [(start: 0, end: 5)]);
      expect(findInText(text, searchQuery('cafe')), [(start: 0, end: 5)]);
    });

    test('letters that only look alike stay different', () {
      expect(found('мои', 'мой'), isEmpty);
      expect(found('がか', 'か'), ['か']);
    });

    test('a phrase is found over a line break and any run of spaces', () {
      expect(found('heat\nengine', 'heat engine'), ['heat\nengine']);
      expect(found('heat \u00A0\t engine', 'heat engine'), hasLength(1));
      expect(found('heat\r\n engine room', 'heat engine'), hasLength(1));
      expect(found('heating engine', 'heat engine'), isEmpty);
    });

    test('what a PDF writes in its own way reads like what is typed', () {
      expect(found('the ﬁrst eﬃcient ﬂow', 'first efficient flow'), [
        'ﬁrst eﬃcient ﬂow',
      ]);
      expect(found('thermo\u0002\r\ndynamics', 'thermodynamics'), [
        'thermo\u0002\r\ndynamics',
      ]);
      expect(
        found('the thermo\uFFFE\ndynamics of', 'thermodynamics of'),
        hasLength(1),
      );
      expect(found('one \u0002 two', 'one two'), hasLength(1));
      expect(found('thermo\u00ADdynamics', 'thermodynamics'), hasLength(1));
      expect(found('ＡＢＣ１２３', 'abc123'), ['ＡＢＣ１２３']);
    });

    test('typographic quotes and dashes answer to the plain ones', () {
      expect(found('It’s “here” 1914–1918', 'it\'s "here" 1914-1918'), [
        'It’s “here” 1914–1918',
      ]);
    });

    test('offsets count UTF-16 units, past an emoji too', () {
      const text = '🔋 battery';
      expect(findInText(text, 'battery'), [(start: 3, end: 10)]);
      expect(text.substring(3, 10), 'battery');
    });

    test('nothing typed finds nothing', () {
      expect(findInText('some text', searchQuery('   ')), isEmpty);
      expect(findInText('', 'a'), isEmpty);
      expect(searchQuery(' \n'), '');
    });

    test('stops at the limit', () {
      expect(findInText('a a a a', 'a', limit: 2), hasLength(2));
    });

    test('a query of one space more finds the same', () {
      expect(searchQuery('  Two   words '), 'two words');
    });
  });
}
