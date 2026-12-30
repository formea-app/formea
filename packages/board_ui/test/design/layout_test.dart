import 'package:board_ui/src/menu/menu_row.dart';
import 'package:board_ui/src/widgets/action_group.dart';
import 'package:board_ui/src/widgets/alert.dart';
import 'package:board_ui/src/widgets/buttons.dart';
import 'package:board_ui/src/widgets/capsule.dart';
import 'package:board_ui/src/widgets/chrome_button.dart';
import 'package:board_ui/src/widgets/controls.dart';
import 'package:board_ui/src/widgets/glass.dart';
import 'package:board_ui/src/widgets/grouped_list.dart';
import 'package:board_ui/src/widgets/notice.dart';
import 'package:board_ui/src/widgets/segmented.dart';
import 'package:board_ui/src/widgets/sheet.dart';
import 'package:board_ui/src/widgets/text_field.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../support/harness.dart' show setSurface;
import 'support/catalog.dart';
import 'support/design_harness.dart';

const _languages = {'en': CatalogText.en, 'es': CatalogText.es};

Future<void> _catalog(WidgetTester tester, String lang, double width) async {
  setSurface(tester, Size(width, 4400));
  await tester.pumpWidget(
    stage(DesignCatalog(text: _languages[lang]!), locale: Locale(lang)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Size _size(Element e) => (e.renderObject! as RenderBox).size;

void _atLeast(
  WidgetTester tester,
  Finder finder, {
  double? width,
  double? height,
}) {
  final found = finder.evaluate().toList();
  expect(found, isNotEmpty, reason: '$finder');
  for (final e in found) {
    final size = _size(e);
    if (width != null) {
      expect(size.width, greaterThanOrEqualTo(width), reason: '${e.widget}');
    }
    if (height != null) {
      expect(size.height, greaterThanOrEqualTo(height), reason: '${e.widget}');
    }
  }
}

Future<void> _openAt320(
  WidgetTester tester,
  String lang,
  void Function(BuildContext context, CatalogText text) open,
) async {
  setSurface(tester, const Size(320, 568));
  late BuildContext screen;
  await tester.pumpWidget(
    stage(
      Builder(
        builder: (context) {
          screen = context;
          return const SizedBox.expand();
        },
      ),
      locale: Locale(lang),
    ),
  );
  open(screen, _languages[lang]!);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  expect(tester.takeException(), isNull);
}

void main() {
  for (final lang in _languages.keys) {
    testWidgets('the catalogue fits a 320 px phone in $lang', (tester) async {
      await _catalog(tester, lang, 320);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('an alert, an action group, a sheet and a notice fit 320 px '
        'in $lang', (tester) async {
      await _openAt320(tester, lang, (c, text) {
        showBoardAlert<int>(
          context: c,
          title: text.alertTitle,
          message: text.alertMessage,
          actions: [
            BoardAlertAction(label: text.create, value: 0, isDefault: true),
            BoardAlertAction(
              label: text.deleteNotebook,
              value: 1,
              destructive: true,
            ),
            const BoardAlertAction(label: 'Cancel', value: 2, isCancel: true),
          ],
        ).ignore();
      });
      await _openAt320(tester, lang, (c, text) {
        showBoardActionGroup<int>(
          context: c,
          title: text.alertTitle,
          message: text.alertMessage,
          actions: [
            BoardAlertAction(label: text.duplicate, value: 0),
            BoardAlertAction(
              label: text.deleteNotebook,
              value: 1,
              destructive: true,
            ),
          ],
        ).ignore();
      });
      await _openAt320(tester, lang, (c, text) {
        showBoardSheet<void>(
          context: c,
          size: BoardSheetSize.content,
          builder: (s) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BoardSheetHeader(
                title: text.paperStyle,
                onClose: () => Navigator.of(s).pop(),
                trailing: BoardButton(
                  label: text.share,
                  style: BoardButtonStyle.plain,
                  size: BoardButtonSize.small,
                  onPressed: () {},
                ),
              ),
              GroupedSection(
                children: [GroupedRow(title: text.pageSize, value: text.lined)],
              ),
            ],
          ),
        ).ignore();
      });
      _atLeast(tester, byKey('sheet:close'), width: 44, height: 44);
      await _openAt320(tester, lang, (c, text) {
        showBoardNotice(
          c,
          message: text.footer,
          icon: LucideIcons.trash2,
          actionLabel: text.undo,
        ).ignore();
      });
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('every control is a 44 px target under a finger', (tester) async {
    await _catalog(tester, 'es', 320);
    _atLeast(tester, find.byType(ChromeButton), width: 44, height: 44);
    _atLeast(tester, find.byType(GlassIconButton), width: 44, height: 44);
    _atLeast(tester, find.byType(BoardButton), width: 44, height: 44);
    _atLeast(tester, find.byType(FilterCapsule), height: 44);
    _atLeast(tester, find.byType(BoardSwitch), width: 44, height: 44);
    _atLeast(tester, find.byType(BoardSlider), height: 44);
    _atLeast(
      tester,
      find.byWidgetPredicate((w) => w is BoardSegmented),
      height: 44,
    );
    _atLeast(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('segment:'),
      ),
      width: 44,
    );
    _atLeast(tester, find.byType(MenuRow), height: 44);
    _atLeast(tester, find.byType(GroupedRow), height: 44);
    _atLeast(tester, find.byType(BoardTextField), height: 44);
    _atLeast(tester, byKey('field:clear'), width: 44);
    _atLeast(tester, find.byType(BoardNotice), height: 44);
    await tester.pump(const Duration(seconds: 5));
  });
}
