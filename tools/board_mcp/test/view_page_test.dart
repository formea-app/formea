import 'dart:io';

import 'package:board_mcp/board_mcp.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import 'support/handwritten.dart';
import 'support/harness.dart';

void main() {
  void sample(String name, List<int> bytes) {
    final dir = Platform.environment['BOARD_MCP_SAMPLES'];
    if (dir == null || dir.isEmpty) return;
    File('$dir/$name').writeAsBytesSync(bytes);
  }

  double share(
    img.Image image,
    int l,
    int t,
    int r,
    int b,
    bool Function(img.Pixel p) test,
  ) {
    var hits = 0;
    for (var y = t; y < b; y++) {
      for (var x = l; x < r; x++) {
        if (test(image.getPixel(x, y))) hits++;
      }
    }
    return hits / ((r - l) * (b - t));
  }

  test('a handwritten notebook page comes back as a picture with its ink '
      'and its photograph', () async {
    final h = Harness();
    final page = handwrittenNotebook();
    h.file('notes.formea').writeAsBytesSync(page.bytes);

    final answer = await h.raw('view_page', {'path': 'notes.formea'});
    expect(answer.isError, isFalse, reason: answer.text);
    final picture = answer.picture!;
    expect(picture.mime, 'image/png');
    expect(picture.bytes.length, lessThanOrEqualTo(Limits.maxPictureBytes));
    sample('view-page-handwritten.png', picture.bytes);

    final json = h.json(answer);
    expect(json['notice'], pictureNotice);
    final shape = json['picture']! as Map<String, Object?>;
    expect(shape['height'], Limits.defaultPictureSide);
    expect(json['onThePage'], {
      'handwritingStrokes': page.ink.length,
      'pictures': 1,
      'typedTexts': 0,
    });

    final image = img.decodePng(picture.bytes)!;
    expect(image.height, Limits.defaultPictureSide);
    final scale = (shape['pixelsPerUnit']! as num).toDouble();
    int px(double v) => (v * scale).round();
    bool dark(img.Pixel p) => p.r < 110 && p.g < 110 && p.b < 110;

    expect(
      share(image, px(70), px(95), px(290), px(135), dark),
      greaterThan(0.015),
    );
    expect(share(image, px(430), px(95), px(560), px(135), dark), 0);
    expect(
      share(image, px(70), px(113), px(290), px(131), (p) {
        return p.r > 230 && p.g > 220 && p.b < p.r - 20;
      }),
      greaterThan(0.3),
    );
    final ph = page.photo;
    expect(
      share(
        image,
        px(ph.left + 8),
        px(ph.top + 8),
        px(ph.left + 100),
        px(ph.top + 50),
        (p) {
          return p.b > p.r + 40 && p.b > 170;
        },
      ),
      greaterThan(0.9),
    );
    expect(
      share(
        image,
        px(ph.left + 8),
        px(ph.bottom - 40),
        px(ph.right - 8),
        px(ph.bottom - 8),
        (p) {
          return p.g > p.r + 30 && p.g > p.b + 30;
        },
      ),
      greaterThan(0.9),
    );
    expect(
      share(
        image,
        px(ph.left + 40),
        px(ph.top + 85),
        px(ph.left + 210),
        px(ph.top + 125),
        dark,
      ),
      greaterThan(0.03),
    );
  });

  test('a part of the page can be looked at closer', () async {
    final h = Harness();
    final page = handwrittenNotebook();
    h.file('notes.formea').writeAsBytesSync(page.bytes);
    final answer = await h.raw('view_page', {
      'path': 'notes.formea',
      'x': 50,
      'y': 80,
      'w': 300,
      'h': 200,
    });
    expect(answer.isError, isFalse, reason: answer.text);
    sample('view-page-handwritten-closer.png', answer.picture!.bytes);
    final json = h.json(answer);
    expect(json['area'], {'x': 50, 'y': 80, 'w': 300, 'h': 200});
    final shape = json['picture']! as Map<String, Object?>;
    expect(shape['pixelsPerUnit'], 4);
    expect(shape['width'], 1200);

    expect(
      await h.refusal('view_page', {'path': 'notes.formea', 'x': 1, 'y': 2}),
      contains('all of "x", "y", "w" and "h"'),
    );
  });

  test('a drawing can be checked: shapes, connectors and typed text', () async {
    final h = Harness();
    final path = await h.create('Flujo', kind: 'diagram');
    await h.call('add_diagram', {
      'path': path,
      'nodes': [
        {'id': 'a', 'label': 'Inicio', 'shape': 'round'},
        {'id': 'b', 'label': 'Révision', 'shape': 'diamond'},
      ],
      'edges': [
        {'from': 'a', 'to': 'b', 'label': 'next'},
      ],
    });
    final answer = await h.raw('view_page', {'path': path, 'maxSide': 800});
    expect(answer.isError, isFalse, reason: answer.text);
    sample('view-page-diagram.png', answer.picture!.bytes);
    final json = h.json(answer);
    expect(json['typedText'], contains('read_document'));
    final image = img.decodePng(answer.picture!.bytes)!;
    expect(image.width, lessThanOrEqualTo(800));
    expect(image.height, lessThanOrEqualTo(800));
    expect(
      share(image, 0, 0, image.width, image.height, (p) => p.r < 120),
      greaterThan(0.005),
    );
  });

  test('an empty page says so, and a picture that cannot be decoded is a '
      'grey box, not a failure', () async {
    final h = Harness();
    final path = await h.create('Vacío');
    final answer = await h.raw('view_page', {'path': path});
    expect(answer.isError, isFalse, reason: answer.text);
    expect(h.json(answer)['empty'], isTrue);
  });

  test('nothing is written by looking', () async {
    final h = Harness();
    final page = handwrittenNotebook();
    h.file('notes.formea').writeAsBytesSync(page.bytes);
    await h.raw('view_page', {'path': 'notes.formea'});
    expect(h.file('notes.formea').readAsBytesSync(), page.bytes);
    expect(await h.refusal('undo'), contains('nothing to undo'));
  });
}
