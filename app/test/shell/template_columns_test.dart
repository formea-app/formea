import 'dart:ui' show Color;

import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/templates/templates.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart' show FlutterTextMeasurer;
import 'package:flutter_test/flutter_test.dart';

import '../support/fonts.dart';

double _luminance(ColorValue c) {
  final color = Color(c.argb);
  return color.computeLuminance();
}

void main() {
  testWidgets('the headings of a board of columns can be read', (tester) async {
    await tester.runAsync(loadAppFonts);
    for (final locale in AppL10n.supportedLocales) {
      final l = lookupAppL10n(locale);
      for (final id in const ['kanban', 'retrospective']) {
        final c = EditorController(
          document: Document.blank(profile: BoardProfile.board),
          shapes: StandardShapes.registry(),
          textMeasurer: FlutterTextMeasurer(),
        );
        documentTemplates.firstWhere((t) => t.id == id).buildInto(c, l);
        final headings = [
          for (final n in c.document.allNodes.whereType<ShapeNode>())
            if (n.shape == 'basic.roundRect') n,
        ];
        expect(headings, hasLength(3));
        for (final h in headings) {
          final where = '$locale ${h.text.plainText}';
          final fill = _luminance((h.fill as SolidFill).color);
          final ink = _luminance(h.textStyle.color);
          expect((fill + 0.05) / (ink + 0.05), greaterThan(7), reason: where);
          final text = c.scene.textLayout(h)!;
          expect(text.result.lines, hasLength(1), reason: where);
          expect(
            text.result.width,
            lessThanOrEqualTo(text.localBox.width),
            reason: where,
          );
        }
        c.dispose();
      }
    }
  });
}
