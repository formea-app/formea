library;

import 'dart:ui' show Locale;

const Map<String, String> appLanguages = {
  'en': 'English',
  'es': 'Español',
  'pt': 'Português',
  'fr': 'Français',
  'de': 'Deutsch',
  'it': 'Italiano',
  'nl': 'Nederlands',
  'pl': 'Polski',
  'tr': 'Türkçe',
  'id': 'Bahasa Indonesia',
  'vi': 'Tiếng Việt',
  'ja': '日本語',
  'ko': '한국어',
  'zh': '简体中文',
  'zh_Hant': '繁體中文',
};

const Set<String> _noWebFont = {'ja', 'ko', 'zh', 'zh_Hant'};

List<String> languagesFor({required bool web}) => [
  for (final code in appLanguages.keys)
    if (!web || !_noWebFont.contains(code)) code,
];

Locale localeOfLanguage(String code) {
  final parts = code.split('_');
  return Locale.fromSubtags(
    languageCode: parts.first,
    scriptCode: parts.length > 1 ? parts[1] : null,
  );
}

List<Locale> supportedLocalesFor({required bool web}) => [
  for (final code in languagesFor(web: web)) localeOfLanguage(code),
];
