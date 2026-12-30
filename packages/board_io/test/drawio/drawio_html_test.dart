import 'package:board_core/board_core.dart';
import 'package:board_io/src/drawio/drawio_html.dart';
import 'package:board_io/src/drawio/entities.dart';
import 'package:test/test.dart';

RichText _html(String value, {List<String>? dropped}) =>
    labelText(value, html: true, onDroppedLink: dropped?.add);

List<(String, bool?, bool?, bool?, bool?, String?)> _runs(RichText t) => [
  for (final r in t.runs)
    (r.text, r.bold, r.italic, r.underline, r.strike, r.link),
];

void main() {
  group('plain labels', () {
    test('kept as written, line endings normalised', () {
      final t = labelText('a <b>not bold</b>\r\nb\rc', html: false);
      expect(t.plainText, 'a <b>not bold</b>\nb\nc');
      expect(t.runs.single.bold, isNull);
    });

    test('empty is empty', () {
      expect(labelText('', html: true).isEmpty, isTrue);
      expect(labelText('', html: false).isEmpty, isTrue);
    });
  });

  group('HTML labels', () {
    test('inline styling becomes runs; spaces keep their own style', () {
      expect(_runs(_html('<b>Bold</b> and <i>italic</i> <u>u</u>')), [
        ('Bold', true, null, null, null, null),
        (' and ', null, null, null, null, null),
        ('italic', null, true, null, null, null),
        (' ', null, null, null, null, null),
        ('u', null, null, true, null, null),
      ]);
    });

    test('a space inside a styled element keeps that style', () {
      expect(_runs(_html('<u>a </u>b')), [
        ('a ', null, null, true, null, null),
        ('b', null, null, null, null, null),
      ]);
      expect(_runs(_html('a<u> b</u>')), [
        ('a', null, null, null, null, null),
        (' b', null, null, true, null, null),
      ]);
    });

    test('nested styling accumulates', () {
      expect(_runs(_html('<b><i>both</i></b><s>gone</s>|<del>x</del>')), [
        ('both', true, true, null, null, null),
        ('gone', null, null, null, true, null),
        ('|', null, null, null, null, null),
        ('x', null, null, null, true, null),
      ]);
    });

    test('style attributes as written by editors', () {
      expect(
        _runs(
          _html(
            '<span style="font-weight: 700">w</span>'
            '<span style="FONT-STYLE:italic">i</span>'
            '<span style="text-decoration: underline line-through">d</span>',
          ),
        ),
        [
          ('w', true, null, null, null, null),
          ('i', null, true, null, null, null),
          ('d', null, null, true, true, null),
        ],
      );
    });

    test('br and blocks break lines; white space collapses', () {
      final t = _html(
        '<div>one</div><div>  two   words </div>line<br>next<br/>'
        '<p>para</p>tail',
      );
      expect(t.plainText, 'one\ntwo words\nline\nnext\npara\ntail');
    });

    test('trailing breaks are dropped, a leading one is kept', () {
      expect(_html('<div>x</div><br><br>').plainText, 'x');
      expect(_html('<br>x').plainText, '\nx');
      expect(
        _html('<div>a</div><br><div>b</div>').plainText,
        'a\n\nb',
        reason: 'a br between two blocks is an empty line',
      );
    });

    test('character references, named and numeric', () {
      expect(
        _html(
          'a &amp; b &lt;c&gt; &eacute; &#233; &#xE9; &nbsp;x &bogus; &',
        ).plainText,
        'a & b <c> é é é  x &bogus; &',
      );
    });

    test('script, style and comments leave no text', () {
      expect(
        _html(
          'a<script>alert(1)</script><style>p{}</style><!-- c -->b'
          '<!-- unterminated',
        ).plainText,
        'ab',
      );
    });

    test('http links are kept, others dropped and reported', () {
      final dropped = <String>[];
      final t = _html(
        '<a href="https://example.com/a?b=1&amp;c=2">ok</a> '
        '<a href=\'javascript:alert(1)\'>bad</a> '
        '<a href=data:text/html,x>data</a>',
        dropped: dropped,
      );
      expect(t.runs.first.link, 'https://example.com/a?b=1&c=2');
      expect(t.runs.where((r) => r.link != null), hasLength(1));
      expect(t.plainText, 'ok bad data');
      expect(dropped, ['javascript:alert(1)', 'data:text/html,x']);
    });

    test('broken markup is tolerated', () {
      expect(
        _html('<b>unclosed <i>and</b> mismatched').plainText,
        'unclosed and mismatched',
      );
      expect(_html('a < b and c').plainText, 'a < b and c');
      expect(_html('trailing <').plainText, 'trailing <');
      expect(_html('<>empty tag<  >').plainText, 'empty tag');
    });

    test('a huge label is linear', () {
      final watch = Stopwatch()..start();
      final t = _html('<b>x</b>' * 50000 + '&' * 100000);
      expect(t.plainText.length, 150000);
      expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
    });
  });

  group('withRunDefaults', () {
    test('fills only what runs leave unsaid', () {
      final t = withRunDefaults(
        RichText(const [TextRun('a', bold: false), TextRun('b')]),
        bold: true,
        italic: true,
      );
      expect(_runs(t), [
        ('a', false, true, null, null, null),
        ('b', true, true, null, null, null),
      ]);
    });
  });

  group('decodeReferences', () {
    test('numeric references outside Unicode are kept', () {
      expect(
        decodeHtmlReferences('&#0;&#xD800;&#x110000;&#65;'),
        '&#0;&#xD800;&#x110000;A',
      );
    });
  });
}
