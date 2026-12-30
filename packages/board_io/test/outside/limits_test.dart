import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_limits.dart';
import 'package:board_io/src/outside/outside_notice.dart';
import 'package:test/test.dart';

import 'support.dart';

Uint8List _pngOfSize(int size, int seed) {
  final head = png(10 + seed, 10);
  return Uint8List(size)..setRange(0, head.length, head);
}

void main() {
  test('an image over 25 MB is skipped with a notice naming it', () {
    final plan = interpretForms({
      'image/png': _pngOfSize(OutsideLimits.maxImageBytes + 1, 0),
    }, fileName: 'huge.png');
    expect(plan.isEmpty, isTrue);
    expect(plan.notices, [
      const OutsideNotice(
        kind: OutsideNoticeKind.imageTooLarge,
        detail: 'huge.png',
      ),
    ]);
  });

  test('an image of exactly 25 MB is kept', () {
    final plan = interpretForms({
      'image/png': _pngOfSize(OutsideLimits.maxImageBytes, 0),
    });
    expect(nodesOf(plan).single, isA<ImageNode>());
  });

  test('a paste stops storing images at 64 MB, with one notice', () {
    const size = 20 * 1024 * 1024;
    final plan = interpret(
      OutsideContent(
        items: [
          for (var i = 0; i < 4; i++)
            OutsideItem(forms: {'image/png': _pngOfSize(size, i)}),
        ],
        origin: OutsideOrigin.drop,
      ),
    );
    expect(nodesOf(plan), hasLength(3));
    expect(plan.notices, [
      const OutsideNotice(kind: OutsideNoticeKind.pasteTooLarge),
    ]);
  });

  test('at most 12 pictures per paste; the rest are counted in one notice', () {
    final plan = interpret(
      OutsideContent(
        items: [
          for (var i = 0; i < 15; i++)
            OutsideItem(forms: {'image/png': png(10 + i, 10)}),
        ],
        origin: OutsideOrigin.drop,
      ),
    );
    expect(nodesOf(plan), hasLength(12));
    expect(plan.notices, [
      const OutsideNotice(kind: OutsideNoticeKind.tooManyPictures, count: 3),
    ]);
  });
}
