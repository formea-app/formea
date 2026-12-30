import 'package:board_core/board_core.dart';
import 'package:board_io/src/container/board_file.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_notice.dart';
import 'package:board_io/src/outside/outside_plan.dart';
import 'package:test/test.dart';

import '../support.dart';

void main() {
  test('a 144-dpi screenshot lands at half its pixel size', () {
    final plan = interpret(fixture('macos_screenshot').content);
    final image = nodesOf(plan).single as ImageNode;
    expect((image.x, image.y, image.w, image.h), (0.0, 0.0, 400.0, 300.0));
  });

  test('the bytes decide the type, not the declared one', () {
    final bytes = jpeg(40, 30, segments: [jfif()]);
    final plan = interpretForms({'image/png': bytes});
    final image = nodesOf(plan).single as ImageNode;
    expect(plan.assets[image.asset]!.mime, 'image/jpeg');
    expect(plan.assets[image.asset]!.id, assetIdOf(bytes));
  });

  test('EXIF orientations 5–8 land with their sides swapped', () {
    final plan = interpretForms({
      'image/jpeg': jpeg(
        400,
        300,
        segments: [exif(bigEndian: false, orientation: 6)],
      ),
    });
    final image = nodesOf(plan).single as ImageNode;
    expect((image.w, image.h), (300.0, 400.0));
  });

  test('a dropped file names the node, its alt text and the asset', () {
    final plan = interpret(
      OutsideContent(
        items: [
          OutsideItem(
            forms: {'application/octet-stream': gif(20, 10)},
            fileName: '/Users/ana/Pictures/Team photo.final.gif',
          ),
        ],
        origin: OutsideOrigin.drop,
      ),
    );
    final image = nodesOf(plan).single as ImageNode;
    expect(image.name, 'Team photo.final');
    expect(image.alt, 'Team photo.final');
    expect(
      plan.assets.values.single.name,
      '/Users/ana/Pictures/Team photo.final.gif',
    );
    expect(plan.assets.values.single.mime, 'image/gif');
  });

  test('stored types are preferred in order: PNG before JPEG', () {
    final plan = interpretForms({
      'image/jpeg': jpeg(10, 10),
      'image/png': png(20, 20),
    });
    expect((nodesOf(plan).single as ImageNode).w, 20);
  });

  test('a TIFF form is passed over for a PNG twin', () {
    final plan = interpretForms({'image/tiff': tiff(), 'image/png': png(8, 9)});
    expect((nodesOf(plan).single as ImageNode).h, 9);
    expect(plan.notices, isEmpty);
  });

  test('an unconverted HEIC is decided with a notice', () {
    final plan = interpretForms({
      'image/heic': ftyp('heic', ['mif1']),
    }, fileName: 'IMG_0001.HEIC');
    expect(plan.nodes, isEmpty);
    expect(plan.notices, [
      const OutsideNotice(
        kind: OutsideNoticeKind.unconvertedImage,
        detail: 'heic',
      ),
    ]);
  });

  test('bytes that are not an image are rejected; the text twin pastes', () {
    final plan = interpretForms({
      'image/png': utf8Bytes('<html>not a picture</html>'),
      'text/plain': utf8Bytes('caption'),
    });
    expect((nodesOf(plan).single as ShapeNode).text.plainText, 'caption');
    expect(plan.notices, [
      const OutsideNotice(
        kind: OutsideNoticeKind.unreadableImage,
        detail: 'image/png',
      ),
    ]);
    expect(plan.decisions.single.rule, 7);
  });

  test('an unreadable image alone gives one notice, not two', () {
    final plan = interpretForms({
      'image/png': utf8Bytes('nope'),
    }, fileName: 'broken.png');
    expect(plan.nodes, isEmpty);
    expect(plan.notices, [
      const OutsideNotice(
        kind: OutsideNoticeKind.unreadableImage,
        detail: 'broken.png',
      ),
    ]);
  });

  test('never larger than 60 % of the viewport, aspect kept, never scaled '
      'up', () {
    const view = OutsideOptions(viewportWidth: 1000, viewportHeight: 500);
    final big = nodesOf(
      interpretForms({'image/png': png(2000, 1000)}, options: view),
    );
    expect(
      ((big.single as ImageNode).w, (big.single as ImageNode).h),
      (600.0, 300.0),
    );
    final tall = nodesOf(
      interpretForms({'image/png': png(100, 1000)}, options: view),
    );
    expect(
      ((tall.single as ImageNode).w, (tall.single as ImageNode).h),
      (30.0, 300.0),
    );
    final small = nodesOf(
      interpretForms({'image/png': png(50, 40)}, options: view),
    );
    expect(
      ((small.single as ImageNode).w, (small.single as ImageNode).h),
      (50.0, 40.0),
    );
  });

  test('the same bytes twice share one asset', () {
    final bytes = png(10, 10);
    final plan = interpret(
      OutsideContent(
        items: [
          OutsideItem(forms: {'image/png': bytes}),
          OutsideItem(forms: {'image/png': bytes}),
        ],
      ),
    );
    final images = nodesOf(plan).cast<ImageNode>();
    expect(images, hasLength(2));
    expect(images.first.asset, images.last.asset);
    expect(plan.assets, hasLength(1));
  });

  test('a WebP keeps its type', () {
    final plan = interpretForms({'image/webp': webpLossless(64, 32)});
    final image = nodesOf(plan).single as ImageNode;
    expect(plan.assets[image.asset]!.mime, 'image/webp');
    expect((image.w, image.h), (64.0, 32.0));
  });
}
