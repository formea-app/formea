import 'dart:async';

import 'package:board_ui/src/theme/board_theme.dart';
import 'package:board_ui/src/theme/density.dart';
import 'package:board_ui/src/widgets/action_group.dart';
import 'package:board_ui/src/widgets/alert.dart';
import 'package:board_ui/src/widgets/buttons.dart';
import 'package:board_ui/src/widgets/grouped_list.dart';
import 'package:board_ui/src/widgets/notice.dart';
import 'package:board_ui/src/widgets/popover.dart';
import 'package:board_ui/src/widgets/sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/catalog.dart';
import 'support/preview_shoot.dart';

const CatalogText _en = CatalogText.en;

Widget _sheetBody(BuildContext context, CatalogText s) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    BoardSheetHeader(
      title: s.create,
      onClose: () => Navigator.of(context).pop(),
    ),
    Padding(
      padding: const EdgeInsets.all(BoardSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BoardSpace.l,
        children: [
          GroupedSection(
            header: s.paper,
            children: [
              GroupedRow(
                title: s.paperStyle,
                value: s.lined,
                chevron: true,
                onTap: () {},
              ),
              GroupedRow(
                title: s.pageSize,
                value: 'A4',
                chevron: true,
                onTap: () {},
              ),
            ],
          ),
          BoardButton(label: s.create, expand: true, onPressed: () {}),
        ],
      ),
    ),
  ],
);

Future<void> _openSheet(BuildContext context, GlobalKey _) async => unawaited(
  showBoardSheet<void>(
    context: context,
    size: BoardSheetSize.content,
    builder: (c) => _sheetBody(c, _en),
  ),
);

Future<void> _openMenu(BuildContext context, GlobalKey anchor) async =>
    unawaited(
      showBoardPopover<void>(
        context: anchor.currentContext!,
        anchor: anchorRectOf(anchor.currentContext!),
        builder: (_) =>
            const SizedBox(width: 250, child: CatalogMenu(text: _en)),
      ),
    );

Future<void> _openAlert(BuildContext context, GlobalKey _) async => unawaited(
  showBoardAlert<bool>(
    context: context,
    title: _en.alertTitle,
    message: _en.alertMessage,
    actions: const [
      BoardAlertAction(label: 'Cancel', value: false, isCancel: true),
      BoardAlertAction(label: 'Delete', value: true, destructive: true),
    ],
  ),
);

Future<void> _openActions(BuildContext context, GlobalKey _) async => unawaited(
  showBoardActionGroup<int>(
    context: context,
    title: _en.alertTitle,
    message: _en.alertMessage,
    actions: [
      BoardAlertAction(label: _en.duplicate, value: 1),
      BoardAlertAction(label: _en.deleteNotebook, value: 2, destructive: true),
    ],
  ),
);

Future<void> _openNotice(BuildContext context, GlobalKey _) async => unawaited(
  showBoardNotice(
    context,
    message: CatalogText.es.pageDeleted,
    icon: LucideIcons.trash2,
    actionLabel: CatalogText.es.undo,
  ),
);

const List<String> _phoneShots = [
  'catalog',
  'root_scrolled',
  'pushed',
  'sheet',
  'menu',
  'menu_submenu',
  'alert',
  'actions',
  'notice_es',
];

String _phoneShot(String what, Brightness b) => what.endsWith('_es')
    ? 'design_${what.substring(0, what.length - 3)}_phone_${b.name}_es'
    : 'design_${what}_phone_${b.name}';

void main() {
  final skip = previewDir == null;

  for (final b in Brightness.values) {
    testWidgets('catalogue, mouse, ${b.name}', skip: skip, (tester) async {
      await shoot(
        tester,
        name: 'design_catalog_mouse_${b.name}',
        size: mouseSize,
        density: BoardDensity.mouse,
        safe: EdgeInsets.zero,
        brightness: b,
        screen: (_) => const DesignCatalog(text: _en, wide: true),
      );
    });
  }

  testWidgets('catalogue, phone, light, Spanish', skip: skip, (tester) async {
    await shoot(
      tester,
      name: 'design_catalog_phone_light_es',
      size: phoneSize,
      locale: const Locale('es'),
      fullHeight: true,
      screen: (_) => const DesignCatalog(text: CatalogText.es),
    );
  });

  for (final b in Brightness.values) {
    Future<void> phone(
      WidgetTester tester,
      String what, {
      Future<void> Function(BuildContext, GlobalKey)? open,
      bool catalog = false,
      Locale locale = const Locale('en'),
    }) => shoot(
      tester,
      name: _phoneShot(what, b),
      size: phoneSize,
      brightness: b,
      locale: locale,
      fullHeight: what == 'catalog',
      screen: (anchor) => catalog
          ? const DesignCatalog(text: _en)
          : PreviewStage(text: _en, anchor: anchor),
      open: open,
    );

    testWidgets('catalogue, phone, ${b.name}', skip: skip, (tester) async {
      await phone(tester, 'catalog', catalog: true);
    });

    testWidgets('root screen scrolled, phone, ${b.name}', skip: skip, (
      tester,
    ) async {
      await phone(
        tester,
        'root_scrolled',
        catalog: true,
        open: (context, _) async {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -300),
          );
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        },
      );
    });

    testWidgets('pushed screen, phone, ${b.name}', skip: skip, (tester) async {
      await phone(tester, 'pushed');
    });

    testWidgets('sheet open, phone, ${b.name}', skip: skip, (tester) async {
      await phone(tester, 'sheet', open: _openSheet);
    });

    testWidgets('menu open, phone, ${b.name}', skip: skip, (tester) async {
      await phone(tester, 'menu', open: _openMenu);
    });

    testWidgets('menu with its submenu, phone, ${b.name}', skip: skip, (
      tester,
    ) async {
      await phone(
        tester,
        'menu_submenu',
        open: (context, anchor) async {
          await _openMenu(context, anchor);
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('catalog:arrange')));
          await tester.pumpAndSettle();
        },
      );
    });

    testWidgets('alert open, phone, ${b.name}', skip: skip, (tester) async {
      await phone(tester, 'alert', open: _openAlert);
    });

    testWidgets('action group open, phone, ${b.name}', skip: skip, (
      tester,
    ) async {
      await phone(tester, 'actions', open: _openActions);
    });

    testWidgets('notice shown, phone, ${b.name}, Spanish', skip: skip, (
      tester,
    ) async {
      await phone(
        tester,
        'notice_es',
        locale: const Locale('es'),
        open: _openNotice,
      );
    });
  }

  testWidgets('sheet open, mouse, dark', skip: skip, (tester) async {
    await shoot(
      tester,
      name: 'design_sheet_mouse_dark',
      size: mouseSize,
      density: BoardDensity.mouse,
      safe: EdgeInsets.zero,
      brightness: Brightness.dark,
      screen: (anchor) => PreviewStage(text: _en, anchor: anchor),
      open: _openSheet,
    );
  });

  testWidgets('menu open, mouse, light', skip: skip, (tester) async {
    await shoot(
      tester,
      name: 'design_menu_mouse_light',
      size: mouseSize,
      density: BoardDensity.mouse,
      safe: EdgeInsets.zero,
      screen: (anchor) => PreviewStage(text: _en, anchor: anchor),
      open: _openMenu,
    );
  });

  testWidgets('alert with three actions, mouse, dark', skip: skip, (
    tester,
  ) async {
    await shoot(
      tester,
      name: 'design_alert_mouse_dark',
      size: mouseSize,
      density: BoardDensity.mouse,
      safe: EdgeInsets.zero,
      brightness: Brightness.dark,
      screen: (anchor) => PreviewStage(text: _en, anchor: anchor),
      open: (context, _) async => unawaited(
        showBoardAlert<int>(
          context: context,
          title: _en.alertTitle,
          message: _en.alertMessage,
          actions: const [
            BoardAlertAction(label: 'Save a copy', value: 1, isDefault: true),
            BoardAlertAction(label: 'Delete', value: 2, destructive: true),
            BoardAlertAction(label: 'Cancel', value: 0, isCancel: true),
          ],
        ),
      ),
    );
  });

  for (final b in Brightness.values) {
    testWidgets('contact sheet, ${b.name}', skip: skip, (tester) async {
      await writeContactSheet(tester, 'design_sheet_${b.name}', [
        for (final what in _phoneShots) _phoneShot(what, b),
      ]);
    });
  }
}
