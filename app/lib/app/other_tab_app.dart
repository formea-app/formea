library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n/app_languages.dart';
import '../l10n/generated/app_l10n.dart';
import '../platform/tab_guard.dart';
import 'boards_app.dart';

class OtherTabApp extends StatefulWidget {
  const OtherTabApp({super.key, required this.guard, this.takeOver = false});

  final TabGuard guard;

  final bool takeOver;

  @override
  State<OtherTabApp> createState() => _OtherTabAppState();
}

class _OtherTabAppState extends State<OtherTabApp> {
  late bool _asked = widget.takeOver;

  @override
  void initState() {
    super.initState();
    if (_asked) widget.guard.askForIt();
  }

  void _useHere() {
    setState(() => _asked = true);
    widget.guard.askForIt();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: AppBrand.displayName,
    debugShowCheckedModeBanner: false,
    theme: boardThemeData(Brightness.light),
    darkTheme: boardThemeData(Brightness.dark),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: supportedLocalesFor(web: kIsWeb),
    home: Builder(
      builder: (context) {
        final l = AppL10n.of(context);
        final t = BoardTheme.of(context);
        final type = BoardType.of(context);
        return Scaffold(
          backgroundColor: t.chrome,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(BoardSpace.l),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.tabElsewhereTitle(AppBrand.displayName),
                      key: const ValueKey('tab:elsewhere'),
                      style: type.title2.copyWith(color: t.text),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: BoardSpace.s),
                    Text(
                      l.tabElsewhereBody,
                      style: type.callout.copyWith(color: t.textMuted),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: BoardSpace.l),
                    BoardButton(
                      key: const ValueKey('tab:useHere'),
                      label: l.tabElsewhereUseHere(AppBrand.displayName),
                      busy: _asked,
                      onPressed: _asked ? null : _useHere,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
