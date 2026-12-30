import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/src/notebook/notebook_setup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults follow the notebook profile', () {
    final s = NotebookSetup.defaults(title: 'Biology');
    expect(s.title, 'Biology');
    expect(s.size.id, 'a4');
    expect(s.template, 'ruled.wide');
    expect(s.paperColor, ColorValue.white);
    expect(s.cover, 'plain');
    expect(s.coverColor, isNull);
  });

  test('pageProps carry the whole paper and drop a backdrop', () {
    const s = NotebookSetup(
      size: PaperSize.letter,
      landscape: true,
      template: 'grid.small',
      paperColor: ColorValue(0xFFFBF6E9),
    );
    expect(s.pageProps, {
      K.paperW: 792.0,
      K.paperH: 612.0,
      K.paper: 'grid.small',
      K.bg: const ColorValue(0xFFFBF6E9).toHex(),
      K.paperAsset: null,
      K.paperAssetPage: null,
    });
    expect(s.paperSize, const Vec2(792, 612));
  });

  test('plain paper is stored as no ruling', () {
    const s = NotebookSetup(template: PaperTemplates.blank);
    expect(s.paperTemplate, isNull);
    expect(s.pageProps.containsKey(K.paper), isTrue);
    expect(s.pageProps[K.paper], isNull);
  });

  test('copyWith keeps, replaces and clears', () {
    const s = NotebookSetup(cover: 'waves', coverColor: ColorValue(0xFF2F6FED));
    expect(s.copyWith(), s);
    expect(s.copyWith(title: 'x').title, 'x');
    expect(s.copyWith(noCover: true).cover, isNull);
    expect(s.copyWith(designColor: true).coverColor, isNull);
    expect(s.copyWith(cover: 'bands').cover, 'bands');
    expect(s.copyWith(noCover: true).coverColor, s.coverColor);
  });

  test('equality is by value', () {
    const a = NotebookSetup(title: 'a', template: 'dots');
    const b = NotebookSetup(title: 'a', template: 'dots');
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == a.copyWith(landscape: true), isFalse);
  });
}
