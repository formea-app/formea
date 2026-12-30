library;

import 'dart:io';

import 'package:board_io/src/svg/svg_exporter.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

import 'support.dart';

const String _goldenPath = 'test/svg/goldens/golden_document.svg';

void main() {
  test('the golden document exports exactly as the golden', () {
    final scene = sceneOf(goldenDocument());
    final svg = SvgExporter.export(
      scene,
      scene.document.pages.first.id,
      assets: goldenAssets,
    );
    XmlDocument.parse(svg);

    final file = File(_goldenPath);
    if (Platform.environment['UPDATE_GOLDENS'] == '1') {
      file
        ..createSync(recursive: true)
        ..writeAsStringSync(svg);
      return;
    }
    expect(
      file.existsSync(),
      isTrue,
      reason: 'missing golden; run with UPDATE_GOLDENS=1 to create it',
    );
    expect(
      svg,
      file.readAsStringSync(),
      reason:
          'SVG differs from $_goldenPath; if intended, regenerate it '
          'with UPDATE_GOLDENS=1 (see the top of this file)',
    );
  });
}
