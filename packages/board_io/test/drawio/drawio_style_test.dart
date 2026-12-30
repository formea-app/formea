import 'package:board_core/board_core.dart';
import 'package:board_io/src/drawio/drawio_shapes.dart';
import 'package:board_io/src/drawio/drawio_style.dart';
import 'package:test/test.dart';

DrawioStyle _s(String style) => DrawioStyle.parse(style);

void main() {
  group('DrawioStyle.parse', () {
    test('keys, bare names and empty parts', () {
      final s = _s('ellipse;whiteSpace=wrap;;html=1; fontSize = 12 ;shadow');
      expect(s.names, ['ellipse', 'shadow']);
      expect(s['whiteSpace'], 'wrap');
      expect(s['fontSize'], '12');
      expect(s.number('fontSize'), 12);
      expect(s.flag('html'), isTrue);
      expect(s.flag('rounded'), isFalse);
      expect(s.flag('endFill', fallback: true), isTrue);
      expect(s.hasName('ellipse'), isTrue);
    });

    test('later keys win', () {
      expect(_s('fillColor=#111111;fillColor=#222222')['fillColor'], '#222222');
    });

    test('a value may contain "="', () {
      expect(_s('link=a=b')['link'], 'a=b');
    });

    test('an embedded Base64 image is joined back across its ";"', () {
      final s = _s('shape=image;image=data:image/png;base64,iVBORw0K;aspect=1');
      expect(s['image'], 'data:image/png;base64,iVBORw0K');
      expect(s['aspect'], '1');
      expect(s.names, isEmpty);
    });

    test('non-finite numbers are absent', () {
      final s = _s('a=NaN;b=Infinity;c=x;d=-2.5');
      expect(s.number('a'), isNull);
      expect(s.number('b'), isNull);
      expect(s.number('c'), isNull);
      expect(s.number('d'), -2.5);
    });

    test('flags read 1 and true only', () {
      final s = _s('a=1;b=true;c=0;d=yes');
      expect(
        [s.flag('a'), s.flag('b'), s.flag('c'), s.flag('d')],
        [true, true, false, false],
      );
    });
  });

  group('parseDrawioColor', () {
    ColorValue? value(String raw) {
      final c = parseDrawioColor(raw);
      return c.kind == ColorKind.value ? c.color : null;
    }

    test('hex forms', () {
      expect(value('#abc'), const ColorValue.rgb(0xAA, 0xBB, 0xCC));
      expect(value('#DAE8FC'), const ColorValue.rgb(0xDA, 0xE8, 0xFC));
      expect(value('#FF000080'), const ColorValue(0x80FF0000));
      expect(parseDrawioColor('#12345').kind, ColorKind.invalid);
      expect(parseDrawioColor('#ggg').kind, ColorKind.invalid);
    });

    test('rgb and rgba', () {
      expect(value('rgb(255, 0, 10)'), const ColorValue.rgb(255, 0, 10));
      expect(value('rgb(100%, 0%, 50%)'), const ColorValue.rgb(255, 0, 128));
      expect(value('rgba(0,0,255,0.5)')!.alpha, 128);
      expect(value('rgba(0 0 255 / 50%)')!.alpha, 128);
      expect(value('rgb(999, -4, 0)'), const ColorValue.rgb(255, 0, 0));
      expect(parseDrawioColor('rgb(1,2)').kind, ColorKind.invalid);
    });

    test('names, case and light-dark', () {
      expect(value('Red'), const ColorValue.rgb(255, 0, 0));
      expect(value('  navy '), const ColorValue.rgb(0, 0, 128));
      expect(
        value('light-dark(#ffffff, rgb(1, 2, 3))'),
        const ColorValue.rgb(255, 255, 255),
      );
      expect(
        value('light-dark(rgb(1, 2, 3), #000000)'),
        const ColorValue.rgb(1, 2, 3),
      );
    });

    test('none, default, absent and invalid', () {
      expect(parseDrawioColor(null).kind, ColorKind.absent);
      expect(parseDrawioColor('').kind, ColorKind.absent);
      expect(parseDrawioColor('none').kind, ColorKind.none);
      expect(parseDrawioColor('transparent').kind, ColorKind.none);
      expect(parseDrawioColor('default').kind, ColorKind.defaultColor);
      expect(parseDrawioColor('inherit').kind, ColorKind.defaultColor);
      expect(parseDrawioColor('chartreuse-ish').kind, ColorKind.invalid);
    });
  });

  group('drawioShapeName', () {
    test('the shape key wins, then a known bare name, else rectangle', () {
      expect(drawioShapeName(_s('ellipse;shape=cloud')), 'cloud');
      expect(drawioShapeName(_s('whiteSpace=wrap;ellipse')), 'ellipse');
      expect(drawioShapeName(_s('swimlane;startSize=20')), 'swimlane');
      expect(drawioShapeName(_s('myStyle;rounded=1')), 'rectangle');
      expect(drawioShapeName(_s('')), 'rectangle');
    });
  });

  group('mapDrawioShape', () {
    test('rectangles follow rounded', () {
      expect(mapDrawioShape('rectangle', rounded: false)!.id, 'basic.rect');
      expect(mapDrawioShape('rectangle', rounded: true)!.id, 'basic.roundRect');
      expect(mapDrawioShape('label', rounded: false)!.id, 'basic.rect');
    });

    test('approximations and turns', () {
      expect(mapDrawioShape('swimlane', rounded: false)!.approximate, isFalse);
      expect(mapDrawioShape('ellipse', rounded: false)!.approximate, isFalse);
      expect(mapDrawioShape('triangle', rounded: false)!.turn, 90);
      expect(mapDrawioShape('mxgraph.aws4.lambda', rounded: false), isNull);
    });
  });

  group('mapDrawioArrow', () {
    test('fill selects the open variant', () {
      expect(mapDrawioArrow('block', filled: true).marker, Marker.triangle);
      expect(
        mapDrawioArrow('block', filled: false).marker,
        Marker.triangleOpen,
      );
      expect(mapDrawioArrow('oval', filled: false).marker, Marker.circleOpen);
      expect(
        mapDrawioArrow('diamondThin', filled: false).marker,
        Marker.diamondOpen,
      );
    });

    test('dash is a slash', () {
      expect(mapDrawioArrow('dash', filled: true), (
        marker: Marker.slash,
        exact: true,
      ));
    });

    test('unknown and approximate arrows are not exact', () {
      expect(mapDrawioArrow('async', filled: true).exact, isFalse);
      expect(mapDrawioArrow('classic', filled: false).exact, isFalse);
      expect(mapDrawioArrow('whatever', filled: true), (
        marker: Marker.arrow,
        exact: false,
      ));
      expect(mapDrawioArrow('none', filled: true).marker, Marker.none);
      expect(mapDrawioArrow('', filled: true).marker, Marker.none);
    });
  });

  group('mapDrawioRoute', () {
    test('curved wins, orthogonal family is an elbow, else straight', () {
      expect(
        mapDrawioRoute(_s('edgeStyle=orthogonalEdgeStyle;curved=1')),
        RouteKind.curve,
      );
      expect(mapDrawioRoute(_s('edgeStyle=elbowEdgeStyle')), RouteKind.elbow);
      expect(
        mapDrawioRoute(_s('edgeStyle=entityRelationEdgeStyle')),
        RouteKind.elbow,
      );
      expect(mapDrawioRoute(_s('edgeStyle=none')), RouteKind.straight);
      expect(mapDrawioRoute(_s('')), RouteKind.straight);
    });
  });

  group('mapDrawioDash', () {
    Dash dash(String style) => mapDrawioDash(_s(style));

    test('solid unless dashed', () {
      expect(dash(''), Dash.solid);
      expect(dash('dashPattern=1 1'), Dash.solid);
    });

    test('dashed by default, dotted for short dashes', () {
      expect(dash('dashed=1'), Dash.dashed);
      expect(dash('dashed=1;dashPattern=8 8'), Dash.dashed);
      expect(dash('dashed=1;dashPattern=1 2'), Dash.dotted);
      expect(dash('dashed=1;dashPattern=1 4 1 4'), Dash.dotted);
    });

    test('dashes of different lengths are dash-dot', () {
      expect(dash('dashed=1;dashPattern=8 4 1 4'), Dash.dashDot);
      expect(dash('dashed=1;dashPattern=12,3,3,3'), Dash.dashDot);
      expect(dash('dashed=1;dashPattern=8 4 8 4'), Dash.dashed);
      expect(dash('dashed=1;dashPattern=8 4 1'), Dash.dashed);
    });

    test('a pattern that is not numbers is a plain dash', () {
      expect(dash('dashed=1;dashPattern=a b c'), Dash.dashed);
    });
  });

  group('directionAngle', () {
    test('clockwise from east', () {
      expect(
        [null, 'east', 'south', 'west', 'north', 'up'].map(directionAngle),
        [0, 0, 90, 180, 270, 0],
      );
    });
  });
}
