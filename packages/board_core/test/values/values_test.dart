import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

const List<Object?> garbage = [
  42,
  <Object?>[],
  <String, Object?>{},
  '??',
  null,
  true,
];

Object? viaText(Object? v) => jsonDecode(jsonEncode(v));

void main() {
  group('ColorValue', () {
    test('codec', () {
      expect(ColorValue.fromJson('#1F2328'), const ColorValue(0xFF1F2328));
      expect(ColorValue.fromJson('#1f2328'), const ColorValue(0xFF1F2328));
      expect(ColorValue.fromJson('#11223380'), const ColorValue(0x80112233));
      expect(const ColorValue(0xFF1F2328).toHex(), '#1F2328');
      expect(const ColorValue(0x80112233).toHex(), '#11223380');
      for (final c in const [
        ColorValue(0xFF000000),
        ColorValue(0x00ABCDEF),
        ColorValue(0x7F010203),
      ]) {
        expect(ColorValue.fromJson(viaText(c.toJson())), c);
      }
      expect(
        const ColorValue(0xFF102030).withOpacity(0.5),
        const ColorValue(0x80102030),
      );
    });

    test('garbage decodes as null', () {
      for (final g in [...garbage, '#12', '#GGGGGG', '#-12345', '123456']) {
        expect(ColorValue.fromJson(g), isNull, reason: '$g');
      }
    });
  });

  group('Fill', () {
    test('codec', () {
      for (final f in const [NoFill(), SolidFill(ColorValue(0xFFABCDEF))]) {
        expect(Fill.fromJson(viaText(f.toJson())), f);
      }
      expect(Fill.fromJson({'type': 'linear'}), const NoFill());
    });

    test('garbage decodes as none', () {
      for (final g in garbage) {
        expect(Fill.fromJson(g), const NoFill());
      }
    });
  });

  group('enums', () {
    test('ids round trip and garbage falls back to the default', () {
      void check<T extends Enum>(
        List<T> values,
        String Function(T) id,
        T Function(Object?) decode,
        T fallback,
      ) {
        for (final v in values) {
          expect(decode(viaText(id(v))), v);
        }
        for (final g in garbage) {
          expect(decode(g), fallback);
        }
      }

      check(Dash.values, (v) => v.id, Dash.fromId, Dash.solid);
      check(HAlign.values, (v) => v.id, HAlign.fromId, HAlign.center);
      check(VAlign.values, (v) => v.id, VAlign.fromId, VAlign.middle);
      check(TextFit.values, (v) => v.id, TextFit.fromId, TextFit.none);
      check(Marker.values, (v) => v.id, Marker.fromId, Marker.none);
      check(
        RouteKind.values,
        (v) => v.id,
        RouteKind.fromId,
        RouteKind.straight,
      );
      check(InkBrush.values, (v) => v.id, InkBrush.fromId, InkBrush.pen);
      check(GridKind.values, (v) => v.id, GridKind.fromId, GridKind.dots);
      check(
        BoardProfile.values,
        (v) => v.id,
        BoardProfile.fromId,
        BoardProfile.board,
      );
      expect(Marker.fromId('??', fallback: Marker.arrow), Marker.arrow);
      expect(Marker.values.map((m) => m.id).toList(), [
        'none',
        'arrow',
        'arrowOpen',
        'triangle',
        'triangleOpen',
        'diamond',
        'diamondOpen',
        'circle',
        'circleOpen',
        'bar',
        'crowOne',
        'crowMany',
        'crowOneOrMany',
        'crowZeroOrOne',
        'crowZeroOrMany',
        'slash',
      ]);
    });
  });

  group('StrokeSpec and TextStyleSpec', () {
    test('stroke codec over its keys', () {
      for (final s in const [
        StrokeSpec(),
        StrokeSpec.none,
        StrokeSpec(
          color: ColorValue(0x80FF0000),
          width: 3.25,
          dash: Dash.dotted,
        ),
      ]) {
        final props = Props(viaText(s.toProps())! as Map<String, Object?>);
        expect(StrokeSpec.fromProps(props), s);
      }
      expect(StrokeSpec.none.toProps()[K.stroke], 'none');
      expect(StrokeSpec.defaults.toProps(omitDefaults: true), isEmpty);
    });

    test('stroke garbage falls back to defaults', () {
      for (final g in garbage) {
        final props = Props({K.stroke: g, K.strokeW: g, K.dash: g});
        expect(
          StrokeSpec.fromProps(props),
          g is num ? StrokeSpec(width: g.toDouble()) : StrokeSpec.defaults,
        );
      }
      expect(StrokeSpec.fromProps(Props({K.strokeW: -2})).width, 1.5);
    });

    test('text style codec and garbage', () {
      const s = TextStyleSpec(
        font: 'Lora',
        fontSize: 18.5,
        color: ColorValue(0xFF123456),
        bold: true,
        italic: true,
        underline: true,
        strike: true,
      );
      final props = Props(viaText(s.toProps())! as Map<String, Object?>);
      expect(TextStyleSpec.fromProps(props), s);
      expect(const TextStyleSpec().toProps(omitDefaults: true), isEmpty);
      for (final g in garbage) {
        final p = Props({
          for (final k in [K.font, K.fontSize, K.tColor, K.bold, K.italic])
            k: g,
        });
        final d = TextStyleSpec.fromProps(p, defaultFontSize: 12);
        expect(d.font, g is String ? g : 'Inter');
        expect(d.fontSize, g is num ? g : 12);
        expect(d.color, ColorValue.ink);
        expect(d.bold == (g == true), isTrue);
      }
    });
  });

  group('RichText', () {
    test('plain text is a string; styled text is a list', () {
      expect(RichText.plain('hi').toJson(), 'hi');
      expect(RichText.empty.toJson(), '');
      final rt = RichText(const [
        TextRun('a', bold: true),
        TextRun('b'),
        TextRun(
          'c',
          italic: false,
          underline: true,
          strike: true,
          code: true,
          color: ColorValue(0xFF00FF00),
          size: 14,
          link: 'https://example.com/x',
        ),
      ]);
      expect(rt.toJson(), [
        {'t': 'a', 'b': true},
        {'t': 'b'},
        {
          't': 'c',
          'i': false,
          'u': true,
          's': true,
          'code': true,
          'c': '#00FF00',
          'sz': 14,
          'l': 'https://example.com/x',
        },
      ]);
      expect(RichText.fromJson(viaText(rt.toJson())), rt);
      expect(rt.plainText, 'abc');
      expect(
        RichText.fromJson(viaText(RichText.plain('x\ny').toJson())),
        RichText.plain('x\ny'),
      );
    });

    test('normalisation: merges equal runs, drops empty ones', () {
      final rt = RichText(const [
        TextRun('a'),
        TextRun(''),
        TextRun('b'),
        TextRun('c', bold: true),
        TextRun('d', bold: true),
      ]);
      expect(rt.runs, const [TextRun('ab'), TextRun('cd', bold: true)]);
      expect(RichText(const [TextRun('')]).isEmpty, isTrue);
    });

    test('garbage decodes as empty; bad runs and links are dropped', () {
      for (final g in [42, <String, Object?>{}, null, true]) {
        expect(RichText.fromJson(g), RichText.empty);
      }
      expect(RichText.fromJson(<Object?>[]), RichText.empty);
      expect(RichText.fromJson('??'), RichText.plain('??'));
      final rt = RichText.fromJson([
        42,
        {'t': 'x', 'l': 'javascript:alert(1)', 'b': 'yes', 'sz': -1},
      ]);
      expect(rt.runs, const [TextRun('x')]);
    });

    test('sanitizeLink keeps trimmed http(s) URLs only', () {
      expect(sanitizeLink('  https://a.example/x  '), 'https://a.example/x');
      expect(sanitizeLink('http://a.example'), 'http://a.example');
      for (final bad in <Object?>[
        '   ',
        '',
        'javascript:alert(1)',
        'https://',
        'file:///etc',
        3,
        null,
      ]) {
        expect(sanitizeLink(bad), isNull, reason: '$bad');
      }
    });
  });

  group('Endpoint', () {
    test('codec', () {
      for (final e in const [
        FreeEndpoint(Vec2(10, 20.5)),
        BoundEndpoint(NodeId('abc'), fallback: Vec2(1, 2)),
        BoundEndpoint(
          NodeId('abc'),
          anchor: FixedAnchor(0.5, 0),
          fallback: Vec2(-3, 4),
        ),
      ]) {
        expect(Endpoint.fromJson(viaText(e.toJson())), e);
      }
      expect(const FreeEndpoint(Vec2(10, 20)).toJson(), {'x': 10, 'y': 20});
      expect(
        const BoundEndpoint(NodeId('n'), anchor: FixedAnchor(0.5, 0)).toJson(),
        {
          'node': 'n',
          'anchor': [0.5, 0],
          'x': 0,
          'y': 0,
        },
      );
    });

    test('garbage decodes as the fallback; bad parts are repaired', () {
      const fb = FreeEndpoint(Vec2(100, 0));
      for (final g in [42, <Object?>[], '??', null, true]) {
        expect(Endpoint.fromJson(g, fallback: fb), fb);
      }
      expect(
        Endpoint.fromJson(<String, Object?>{}),
        const FreeEndpoint(Vec2.zero),
      );
      expect(
        Endpoint.fromJson({'node': 'ok', 'anchor': '??', 'x': 'a'}),
        const BoundEndpoint(NodeId('ok')),
      );
      expect(
        Endpoint.fromJson({'node': 'bad id!', 'x': 1, 'y': 2}),
        const FreeEndpoint(Vec2(1, 2)),
      );
      for (final g in garbage) {
        expect(Anchor.fromJson(g), const AutoAnchor());
      }
    });
  });

  group('json helpers', () {
    test('jsonEquals / jsonHash', () {
      expect(jsonEquals(1, 1.0), isTrue);
      expect(jsonHash(1), jsonHash(1.0));
      expect(
        jsonEquals(
          {
            'a': [1, 2],
          },
          {
            'a': [1.0, 2],
          },
        ),
        isTrue,
      );
      expect(jsonEquals({'a': 1, 'b': 2}, {'b': 2, 'a': 1}), isTrue);
      expect(jsonHash({'a': 1, 'b': 2}), jsonHash({'b': 2, 'a': 1}));
      expect(jsonEquals([1, 2], [2, 1]), isFalse);
      expect(jsonEquals({'a': null}, <String, Object?>{}), isFalse);
    });

    test('jsonFreeze is deep and idempotent', () {
      final f =
          jsonFreeze({
                'a': [
                  1,
                  {'b': 2},
                ],
              })!
              as Map<String, Object?>;
      expect(() => (f['a']! as List<Object?>).add(3), throwsUnsupportedError);
      expect(identical(jsonFreeze(f), f), isTrue);
      expect(() => jsonFreeze({'a': const Vec2(1, 2)}), throwsArgumentError);
    });

    test('roundCoord and jsonNum', () {
      expect(roundCoord(1.23456), 1.235);
      expect(jsonNum(10.0), 10);
      expect(jsonNum(10.0), isA<int>());
      expect(jsonNum(0.1 + 0.2), 0.3);
      expect(jsonNum(-0.0001), 0);
    });
  });
}
