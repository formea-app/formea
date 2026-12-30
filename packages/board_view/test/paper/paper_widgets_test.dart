import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/src/paper/art_picture_cache.dart';
import 'package:board_view/src/paper/cover_view.dart';
import 'package:board_view/src/paper/paper_preview.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _boxed(double side, Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: SizedBox(width: side, height: side, child: child),
  ),
);

void main() {
  for (final side in [64.0, 400.0]) {
    testWidgets('every template previews without overflow at $side px', (
      tester,
    ) async {
      for (final t in PaperTemplates.all) {
        for (final paper in PaperColors.all) {
          await tester.pumpWidget(
            _boxed(side, PaperPreview(template: t.id, color: paper.color)),
          );
          expect(tester.takeException(), isNull, reason: t.id);
        }
      }
      await tester.pumpWidget(
        _boxed(
          side,
          const Center(
            child: PaperPreview(paperWidth: 841.89, paperHeight: 595.28),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final box = tester.getSize(find.byType(PaperPreview));
      expect(box.width, side);
      expect(box.height, closeTo(side * 595.28 / 841.89, 0.01));
    });

    testWidgets('every cover shows without overflow at $side px', (
      tester,
    ) async {
      for (final d in CoverDesigns.all) {
        for (final title in [null, '', 'Biology', 'A very long title ' * 6]) {
          await tester.pumpWidget(
            _boxed(side, CoverView(design: d.id, title: title)),
          );
          expect(tester.takeException(), isNull, reason: '${d.id} $title');
          final hasTitle = title != null && title.isNotEmpty;
          expect(find.byType(Text), hasTitle ? findsOneWidget : findsNothing);
        }
      }
    });
  }

  testWidgets(
    'a title is one or two lines with an ellipsis, inside its plate',
    (tester) async {
      await tester.pumpWidget(
        _boxed(300, CoverView(design: 'plain', title: 'Notes ' * 40)),
      );
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.maxLines, 2);
      expect(text.overflow, TextOverflow.ellipsis);
      final cover = tester.getRect(find.byType(CoverView));
      final label = tester.getRect(find.byType(Text));
      final area = CoverDesigns.resolve('plain')!.titleArea!;
      expect(
        label.left,
        greaterThanOrEqualTo(cover.left + area.left * cover.width),
      );
      expect(
        label.right,
        lessThanOrEqualTo(cover.left + area.right * cover.width),
      );
      expect(
        label.top,
        greaterThanOrEqualTo(cover.top + area.top * cover.height),
      );
      expect(
        label.bottom,
        lessThanOrEqualTo(cover.top + area.bottom * cover.height + 0.5),
      );
    },
  );

  testWidgets('unknown ids fall back to plain paper and the first cover', (
    tester,
  ) async {
    await tester.pumpWidget(_boxed(120, const PaperPreview(template: 'nope')));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      _boxed(120, const CoverView(design: 'nope', title: 'X')),
    );
    expect(tester.takeException(), isNull);
  });

  test('the picture cache records once per key and evicts the oldest', () {
    final cache = ArtPictureCache(capacity: 2);
    var builds = 0;
    List<ShapeDetail> build() {
      builds++;
      return CoverDesigns.all.first.build(40, 50, const ColorValue(0xFF2F6FED));
    }

    final a = cache.obtain('a', build);
    expect(cache.obtain('a', build), same(a));
    expect(builds, 1);
    cache
      ..obtain('b', build)
      ..obtain('a', build)
      ..obtain('c', build);
    expect(cache.length, 2);
    expect(builds, 3);
    cache.obtain('b', build);
    expect(builds, 4, reason: 'b was the least recently used and went');
    cache.clear();
    expect(cache.length, 0);
  });
}
