import 'dart:io' show Platform;

import 'package:board_app/app/app_services.dart';
import 'package:board_app/app/boards_app.dart';
import 'package:board_app/l10n/app_languages.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final List<String> testLanguages =
    switch (Platform.environment['FORMEA_TEST_LANGUAGES']) {
      null || '' => const ['en', 'es', 'de', 'ja'],
      'all' => appLanguages.keys.toList(),
      final codes => codes.split(','),
    };

const List<double> testWidths = [360, 800, 1400];

void setWindow(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<ShellController> pumpApp(
  WidgetTester tester,
  AppServices services, {
  double width = 1400,
  String language = 'en',
  Widget Function(Widget app)? wrap,
}) async {
  setWindow(tester, Size(width, width < 700 ? 760 : 900));
  await services.settings.update(
    (s) => s.copyWith(languageCode: (value: language)),
  );
  final shell = ShellController(services);
  addTearDown(shell.dispose);
  final app = BoardsApp(services: services, shell: shell);
  await tester.pumpWidget(wrap?.call(app) ?? app);
  await tester.pump();
  return shell;
}

Future<void> frames(WidgetTester tester, [int count = 5]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
