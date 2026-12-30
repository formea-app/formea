library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/app_languages.dart';
import '../l10n/generated/app_l10n.dart';
import '../storage/settings_store.dart';

String languageLabel(AppL10n l, String? code) =>
    appLanguages[code] ?? l.languageSystem;

Future<void> showLanguageSheet(BuildContext context, SettingsStore store) =>
    showBoardSheet<void>(
      context: context,
      builder: (context) => _LanguageSheet(store: store),
    );

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet({required this.store});

  final SettingsStore store;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final current = store.value.languageCode ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.settingsLanguage,
          onClose: () => closeRouteOf(context),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.l,
              0,
              BoardSpace.l,
              BoardSpace.xl,
            ),
            children: [
              GroupedSection(
                children: [
                  for (final code in ['', ...languagesFor(web: kIsWeb)])
                    GroupedRow(
                      key: ValueKey('settings:language:$code'),
                      title: languageLabel(l, code),
                      trailing: code == current
                          ? Icon(LucideIcons.check, size: 20, color: t.accent)
                          : const SizedBox(width: 20),
                      onTap: () {
                        closeRouteOf(context);
                        store.update(
                          (s) => s.copyWith(
                            languageCode: (value: code.isEmpty ? null : code),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
