import 'package:board_core/board_core.dart';
import 'package:board_view/src/render/paint_context.dart';
import 'package:board_view/src/render/picture_cache.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  late TestBoard b;
  late NodePictureCache cache;

  setUp(() {
    b = TestBoard();
    cache = NodePictureCache(b.scene, context: PaintContext(text: b.measurer));
  });
  tearDown(() => cache.dispose());

  NodePicture entry(NodeId id) => cache.entryFor(b.node(id))!;

  NodeId box({bool shadow = false, String text = ''}) => b.shape(
    ShapeNode.createProps(
      w: 80,
      h: 40,
      fill: const SolidFill(ColorValue(0xFFFF0000)),
      shadow: shadow,
      text: RichText.plain(text),
    ),
  );

  test(
    'moving, rotating and flipping reuse the picture; the matrix follows',
    () {
      final id = box();
      final first = entry(id).picture();
      expect(cache.recordings, 1);

      b.update(id, {K.x: 300.0, K.y: -20.0});
      b.update(id, {K.rot: 30.0});
      b.update(id, {K.flipH: true});
      final e = entry(id);
      expect(identical(e.picture(), first), isTrue);
      expect(cache.recordings, 1);
      final m = e.matrix;
      final toPage = b.scene.boxOf(id)!.toPage;
      expect(m[12], closeTo(toPage.tx, 1e-9));
      expect(m[13], closeTo(toPage.ty, 1e-9));
      expect(m[0], closeTo(toPage.a, 1e-9));
    },
  );

  test('paint, size and text changes record again', () {
    final id = box(text: 'hi');
    entry(id).picture();
    var n = cache.recordings;
    for (final patch in <Map<String, Object?>>[
      {K.fill: const SolidFill(ColorValue(0xFF00FF00)).toJson()},
      {K.w: 120.0},
      {K.text: RichText.plain('other').toJson()},
      {K.tColor: const ColorValue(0xFF0000FF).toJson()},
      {K.opacity: 0.5},
    ]) {
      b.update(id, patch);
      entry(id).picture();
      expect(cache.recordings, n + 1, reason: '$patch');
      n = cache.recordings;
    }
  });

  test(
    'a connector records again when its route changes, not when it is renamed',
    () {
      final target = box();
      final c = b.add(
        NodeKind.connector,
        ConnectorNode.createProps(
          from: const FreeEndpoint(Vec2(-100, 100)),
          to: BoundEndpoint(target),
        ),
      );
      expect(entry(c).pageSpace, isTrue);
      entry(c).picture();
      expect(cache.recordings, 1);
      b.update(c, {K.name: 'renamed'});
      entry(c).picture();
      expect(cache.recordings, 1);
      b.update(target, {K.x: 200.0});
      entry(c).picture();
      expect(cache.recordings, 2);
    },
  );

  test('text-free pictures are recorded only when asked for', () {
    final plain = box();
    final e = entry(plain);
    expect(e.hasText, isFalse);
    expect(identical(e.picture(withText: false), e.picture()), isTrue);
    expect(cache.recordings, 1);

    final texted = box(text: 'label');
    final t = entry(texted);
    expect(t.hasText, isTrue);
    expect(t.maxFontSize, greaterThan(0));
    final full = t.picture();
    final bare = t.picture(withText: false);
    expect(identical(full, bare), isFalse);
    expect(cache.recordings, 3);
  });

  test('shadows are a separate picture, offset downwards on the page', () {
    final id = box(shadow: true);
    b.update(id, {K.rot: 90.0});
    final e = entry(id);
    expect(e.shadow, isNotNull);
    expect(entry(box()).shadow, isNull);
    expect(e.shadowMatrix[12] - e.matrix[12], closeTo(0, 1e-9));
    expect(e.shadowMatrix[13] - e.matrix[13], closeTo(2, 1e-9));
  });

  test('eviction keeps the current frame and disposes the oldest pictures', () {
    cache.dispose();
    cache = NodePictureCache(
      b.scene,
      capacity: 2,
      context: PaintContext(text: b.measurer),
    );
    final ids = [box(), box(), box()];
    cache.beginFrame();
    final pictures = [for (final id in ids) entry(id).picture()];
    cache.endFrame();
    expect(cache.length, 3);

    cache.beginFrame();
    entry(ids[1]);
    entry(ids[2]);
    cache.endFrame();
    expect(cache.length, 2);
    expect(pictures[0].debugDisposed, isTrue);
    expect(pictures[1].debugDisposed, isFalse);
  });

  test('invalidate and clear dispose pictures', () {
    final id = box();
    final p = entry(id).picture();
    cache.invalidate(id);
    expect(p.debugDisposed, isTrue);
    expect(cache.length, 0);
    final q = entry(id).picture();
    cache.clear();
    expect(q.debugDisposed, isTrue);
  });

  test('deleting a node drops its picture; undoing records it again', () {
    final kept = box();
    final gone = box();
    final keptPicture = entry(kept).picture();
    final gonePicture = entry(gone).picture();
    final history = History(b.doc);
    b.doc.apply(Transaction([DeleteOp(gone)]));
    expect(gonePicture.debugDisposed, isTrue);
    expect(keptPicture.debugDisposed, isFalse);
    expect(cache.length, 1);

    final before = cache.recordings;
    history.undo();
    entry(gone).picture();
    expect(cache.recordings, before + 1);
    expect(cache.length, 2);
  });

  test('a new background drops connector pictures only', () {
    final s = box();
    final c = b.add(
      NodeKind.connector,
      ConnectorNode.createProps(
        from: const FreeEndpoint(Vec2.zero),
        to: const FreeEndpoint(Vec2(50, 50)),
      ),
    );
    final sp = entry(s).picture();
    final cp = entry(c).picture();
    cache.background = const ColorValue(0xFF101010);
    expect(cp.debugDisposed, isTrue);
    expect(sp.debugDisposed, isFalse);
    expect(cache.background, const ColorValue(0xFF101010));
  });

  test('structure nodes have no entry', () {
    expect(cache.entryFor(b.node(b.page)), isNull);
    expect(cache.entryFor(b.node(b.layer)), isNull);
  });
}
