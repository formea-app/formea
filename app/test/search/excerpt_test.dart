import 'package:board_app/search/excerpt.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter_test/flutter_test.dart';

Excerpt of(String text, String typed) =>
    excerptOf(text, findInText(text, searchQuery(typed), limit: 1).first);

void main() {
  test('a short text is shown whole, its lines as one', () {
    expect(of('The heart\nhas four\tchambers', 'four'), (
      before: 'The heart has ',
      match: 'four',
      after: ' chambers',
    ));
  });

  test('a long text is cut between words, with an ellipsis where cut', () {
    final text = '${'left ' * 40}needle ${'right ' * 40}';
    final e = of(text, 'needle');
    expect(e.before, startsWith('…left '));
    expect(e.before.length, lessThanOrEqualTo(excerptBefore + 1));
    expect(e.after, endsWith('right…'));
    expect(e.after.length, lessThanOrEqualTo(excerptAfter + 1));
  });

  test('one long word fills the room before the match', () {
    final e = of('${'x' * 200}needle', 'needle');
    expect(e.before, '…${'x' * excerptBefore}');
  });

  test('what a PDF writes and nobody sees is left out', () {
    final e = of('about thermo\u0002\r\ndynamics today', 'dynamics');
    expect(e.before + e.match + e.after, 'about thermodynamics today');
  });

  test('an emoji is never cut in two', () {
    final text = '${'🔋' * 40}needle${'🔋' * 60}';
    final e = of(text, 'needle');
    for (final s in [e.before, e.after]) {
      expect(s.runes.any((r) => r >= 0xD800 && r <= 0xDFFF), isFalse);
    }
  });
}
