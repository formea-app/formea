import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/src/paper/cover_view.dart';
import 'package:board_view/src/paper/paper_preview.dart';
import 'package:board_view/src/render/fonts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const Color _desk = Color(0xFFE9EBEF);

final TextStyle _label = TextStyle(
  fontFamily: BoardFonts.engineFamily(BoardFonts.jetBrainsMono),
  fontSize: 13,
  color: const Color(0xFF3A3F45),
);

const List<String> _titles = [
  'Biology',
  'History notes',
  'Calculus II',
  'Física — autumn semester with a very long title',
  'Chemistry',
  'Journal',
];

Widget _cell(double w, double h, Widget child) => Padding(
  padding: const EdgeInsets.only(right: 12),
  child: SizedBox(width: w, height: h, child: child),
);

Widget _labelled(String label, Widget row) => Padding(
  padding: const EdgeInsets.fromLTRB(0, 0, 28, 22),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: _label),
      const SizedBox(height: 6),
      row,
    ],
  ),
);

Widget _templates() => Wrap(
  children: [
    for (final t in PaperTemplates.all)
      _labelled(
        t.id,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final p in [
              PaperColors.white,
              PaperColors.cream,
              PaperColors.dark,
            ])
              _cell(150, 212, PaperPreview(template: t.id, color: p.color)),
            _cell(
              120,
              212,
              PaperPreview(template: t.id, paperWidth: 360, paperHeight: 640),
            ),
            _cell(
              300,
              212,
              PaperPreview(
                template: t.id,
                paperWidth: 841.89,
                paperHeight: 595.28,
                color: PaperColors.yellow.color,
              ),
            ),
          ],
        ),
      ),
  ],
);

Widget _covers() {
  const palette = CoverDesigns.palette;
  final designs = CoverDesigns.all;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        children: [
          for (var i = 0; i < designs.length; i++)
            () {
              final d = designs[i];
              final home = palette.indexOf(d.defaultColor);
              return _labelled(
                '${d.id} · ${d.group}',
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final k in [0, 3, 5])
                      _cell(
                        150,
                        200,
                        CoverView(
                          design: d.id,
                          color: palette[(home + k) % palette.length],
                          title: _titles[(i + k) % _titles.length],
                        ),
                      ),
                    _cell(96, 128, CoverView(design: d.id, title: 'Notes')),
                    _cell(64, 85, CoverView(design: d.id)),
                  ],
                ),
              );
            }(),
        ],
      ),
      Wrap(
        children: [
          for (var i = 0; i < designs.length; i++)
            _labelled(
              designs[i].id,
              _cell(
                240,
                320,
                CoverView(
                  design: designs[i].id,
                  title: i.isEven ? _titles[i % _titles.length] : null,
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

Future<void> _shoot(
  WidgetTester tester,
  String file,
  Size size,
  Widget content,
) async {
  final boundary = GlobalKey();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: boundary,
        child: ColoredBox(
          color: _desk,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 0, 0),
            child: Align(alignment: Alignment.topLeft, child: content),
          ),
        ),
      ),
    ),
  );
  expect(tester.takeException(), isNull);
  await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('build/previews/$file')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(
    () => BoardFonts.loadWith(
      (asset) async => ByteData.sublistView(await File(asset).readAsBytes()),
    ),
  );

  testWidgets('paper templates contact sheet', (tester) async {
    await _shoot(
      tester,
      'paper_templates.png',
      const Size(1960, 2640),
      _templates(),
    );
    expect(File('build/previews/paper_templates.png').existsSync(), isTrue);
  });

  testWidgets('covers contact sheet', (tester) async {
    await _shoot(tester, 'covers.png', const Size(2150, 2040), _covers());
    expect(File('build/previews/covers.png').existsSync(), isTrue);
  });
}
