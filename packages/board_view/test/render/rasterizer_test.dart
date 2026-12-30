import 'dart:ui' show Canvas, PictureRecorder;

import 'package:board_core/board_core.dart';
import 'package:board_view/src/render/connector_painter.dart';
import 'package:board_view/src/render/rasterizer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_support.dart';

int alphaOf(int argb) => (argb >> 24) & 0xFF;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  test('a copied selection: its bounds plus the margin, see-through, '
      'hollow markers still in the page colour', () async {
    final b = TestBoard();
    const pageColour = ColorValue(0xFFFFF4C0);
    b.update(b.page, {K.bg: pageColour.toJson()});
    final selected = b.shape(
      ShapeNode.createProps(
        x: 100,
        y: 100,
        w: 60,
        h: 40,
        fill: const SolidFill(ColorValue(0xFFFF0000)),
        stroke: StrokeSpec.none,
      ),
    );
    final arrow = b.add(
      NodeKind.connector,
      ConnectorNode.createProps(
        from: const FreeEndpoint(Vec2(100, 200)),
        to: const FreeEndpoint(Vec2(180, 200)),
        endMarker: Marker.triangleOpen,
        stroke: const StrokeSpec(color: ColorValue.black, width: 4),
      ),
    );
    b.shape(
      ShapeNode.createProps(
        x: 400,
        y: 400,
        w: 50,
        h: 50,
        fill: const SolidFill(ColorValue(0xFF0000FF)),
      ),
    );

    final bounds = b.scene
        .boundsOfAll([selected, arrow])!
        .inflate(rasterContentMargin);
    final image = await renderPageToImage(
      b.scene,
      b.page,
      only: [selected, arrow],
      background: ColorValue.transparent,
      pixelRatio: 1,
    );
    final px = await Pixels.of(image);
    expect(image.width, bounds.width.ceil());
    expect(image.height, bounds.height.ceil());

    int at(double x, double y) =>
        px.at((x - bounds.left).floor(), (y - bounds.top).floor());
    expect(alphaOf(px.at(1, 1)), 0);
    expect(alphaOf(at(170, 150)), 0);
    expect(at(130, 120), 0xFFFF0000);
    expect(at(168, 200), pageColour.argb, reason: hex(at(168, 200)));
    image.dispose();
  });

  test('an opaque background fills the image and the hollow markers', () async {
    final b = TestBoard();
    b.add(
      NodeKind.connector,
      ConnectorNode.createProps(
        from: const FreeEndpoint(Vec2(0, 50)),
        to: const FreeEndpoint(Vec2(80, 50)),
        endMarker: Marker.triangleOpen,
        stroke: const StrokeSpec(color: ColorValue.black, width: 4),
      ),
    );
    const bg = ColorValue(0xFF20C0A0);
    final image = await renderPageToImage(
      b.scene,
      b.page,
      area: const Rect2.fromLTRB(0, 0, 100, 100),
      background: bg,
      pixelRatio: 1,
    );
    final px = await Pixels.of(image);
    expect(px.at(5, 5), bg.argb);
    expect(px.at(68, 50), bg.argb, reason: hex(px.at(68, 50)));
    image.dispose();
  });

  test('nothing to draw gives a 1 × 1 transparent image', () async {
    final b = TestBoard();
    final image = await renderPageToImage(b.scene, b.page);
    expect((image.width, image.height), (1, 1));
    expect(alphaOf((await Pixels.of(image)).at(0, 0)), 0);
    image.dispose();
  });

  test('huge areas are scaled down to the largest side', () async {
    final b = TestBoard();
    b.shape(ShapeNode.createProps(w: 10, h: 10));
    final image = await renderPageToImage(
      b.scene,
      b.page,
      area: const Rect2.fromLTRB(0, 0, 40000, 100),
      pixelRatio: 1,
    );
    expect(image.width, lessThanOrEqualTo(maxRasterSide));
    image.dispose();
  });

  test(
    'a circuit that branches has its dot, unless one wire goes alone',
    () async {
      final b = TestBoard();
      NodeId resistor(double x, double y) => b.shape(
        ShapeNode.createProps(x: x, y: y, w: 60, h: 32, shape: 'elec.resistor'),
      );
      final v = resistor(0, 100);
      final wires = [
        for (final y in const [0.0, 200.0])
          b.add(
            NodeKind.connector,
            ConnectorNode.createProps(
              from: BoundEndpoint(
                v,
                anchor: const FixedAnchor(1, 0.5),
                fallback: Vec2.zero,
              ),
              to: BoundEndpoint(
                resistor(200, y),
                anchor: const FixedAnchor(0, 0.5),
                fallback: Vec2.zero,
              ),
              route: RouteKind.elbow,
              endMarker: Marker.none,
            ),
          ),
      ];
      final joint = b.scene.wireJoints(b.page).single;
      Future<int> inkAround(Iterable<NodeId>? only) async {
        const side = 16.0;
        final image = await renderPageToImage(
          b.scene,
          b.page,
          only: only,
          area: Rect2.fromCenter(joint.position, side, side),
          background: ColorValue.transparent,
          pixelRatio: 4,
        );
        final px = await Pixels.of(image);
        var n = 0;
        for (var y = 0; y < image.height; y++) {
          for (var x = 0; x < image.width; x++) {
            if (alphaOf(px.at(x, y)) > 128) n++;
          }
        }
        image.dispose();
        return n;
      }

      final all = await inkAround(null);
      final one = await inkAround([wires.first]);
      expect(all - one, greaterThan(100));
    },
  );

  test('where two wires share a stretch the line is as thin as one', () async {
    final b = TestBoard();
    NodeId resistor(double x, double y) => b.shape(
      ShapeNode.createProps(x: x, y: y, w: 60, h: 32, shape: 'elec.resistor'),
    );
    final v = resistor(0, 100);
    final wires = [
      for (final y in const [0.0, 200.0])
        b.add(
          NodeKind.connector,
          ConnectorNode.createProps(
            from: BoundEndpoint(
              v,
              anchor: const FixedAnchor(1, 0.5),
              fallback: Vec2.zero,
            ),
            to: BoundEndpoint(
              resistor(200, y),
              anchor: const FixedAnchor(0, 0.5),
              fallback: Vec2.zero,
            ),
            route: RouteKind.elbow,
            endMarker: Marker.none,
            stroke: const StrokeSpec(color: ColorValue.black, width: 1.5),
          ),
        ),
    ];
    final run = b.scene.sharedRuns(b.page)[wires.last]!.single;
    final dot = b.scene.wireJoints(b.page).single;
    final area = Rect2.fromLTRB(
      run.area.left + 6,
      run.area.top - 1,
      dot.position.x - dot.radius - 2,
      run.area.bottom + 1,
    );
    expect(area.width, greaterThan(4));
    Future<List<int>> pixels(Iterable<NodeId>? only) async {
      final image = await renderPageToImage(
        b.scene,
        b.page,
        only: only,
        area: area,
        background: ColorValue.white,
        pixelRatio: 1,
      );
      final px = await Pixels.of(image);
      final out = [
        for (var y = 0; y < image.height; y++)
          for (var x = 0; x < image.width; x++) px.at(x, y),
      ];
      image.dispose();
      return out;
    }

    final alone = await pixels([wires.first]);
    expect(alone.toSet().length, greaterThan(1), reason: 'the line is there');
    expect(await pixels(wires), alone);
    expect(await pixels([wires.last]), alone);
  });

  testWidgets('the dot of a joint is as wide however far it is seen from', (
    tester,
  ) async {
    const joint = WireJoint(
      position: Vec2(50, 50),
      radius: 3,
      color: ColorValue.black,
      opacity: 1,
      wires: [],
    );
    for (final (zoom, across) in const [(0.3, 5), (0.5, 5), (2.0, 12)]) {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)..scale(zoom);
      paintWireJoints(canvas, const [joint], zoom: zoom);
      await tester.runAsync(() async {
        final image = await recorder.endRecording().toImage(200, 200);
        final px = await Pixels.of(image);
        final y = (50 * zoom).floor();
        final row = [for (var x = 0; x < 200; x++) px.at(x, y)];
        final dark = row.where((c) => c != row.last).length;
        expect(dark, inInclusiveRange(across - 1, across + 1), reason: '$zoom');
        image.dispose();
      });
    }
  });

  test('a line painted later does not cross out a label', () async {
    final b = TestBoard();
    NodeId line(String text, ColorValue color) => b.add(
      NodeKind.connector,
      ConnectorNode.createProps(
        from: const FreeEndpoint(Vec2(0, 0)),
        to: const FreeEndpoint(Vec2(300, 0)),
        endMarker: Marker.none,
        stroke: StrokeSpec(color: color, width: 4),
        text: RichText.plain(text),
      ),
    );
    const red = ColorValue(0xFFFF0000);
    final named = line('reads', ColorValue.black);
    final later = line('', red);
    final plate = b.scene.labelsOf(named).single.plate;

    Future<bool> redInLabel(Iterable<NodeId>? only) async {
      final image = await renderPageToImage(
        b.scene,
        b.page,
        only: only,
        area: plate.inflate(-1),
        background: ColorValue.white,
        pixelRatio: 2,
      );
      final px = await Pixels.of(image);
      final found = [
        for (var y = 0; y < image.height; y++)
          for (var x = 0; x < image.width; x++) px.at(x, y),
      ].contains(red.argb);
      image.dispose();
      return found;
    }

    expect(await redInLabel(null), isFalse);
    expect(await redInLabel([later]), isTrue);
  });
}
