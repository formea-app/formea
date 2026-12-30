import 'dart:convert';
import 'dart:io';

final Map<String, Map<String, String>> _loaded = {};

Map<String, String> _wordsOf(String language) =>
    _loaded.putIfAbsent(language, () {
      final file = File('test/support/store_words/$language.json');
      if (!file.existsSync()) return const {};
      return (jsonDecode(file.readAsStringSync()) as Map<String, Object?>)
          .cast<String, String>();
    });

String storeWord(String language, String en, String es) => switch (language) {
  'en' => en,
  'es' => es,
  _ => _wordsOf(language)[en] ?? en,
};

const Set<String> _penLanguages = {
  'en',
  'es',
  'pt',
  'fr',
  'de',
  'it',
  'nl',
  'id',
};

String Function(String en, String es) handwrittenWords(String language) =>
    (en, es) =>
        storeWord(_penLanguages.contains(language) ? language : 'en', en, es);
