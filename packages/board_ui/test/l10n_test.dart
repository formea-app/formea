import 'dart:convert';
import 'dart:io';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Map<String, Object?> _arb(String locale) =>
    (jsonDecode(File('lib/src/l10n/board_$locale.arb').readAsStringSync())
            as Map<String, Object?>)
        .map(MapEntry.new);

Set<String> _messageKeys(Map<String, Object?> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

Set<String> _placeholders(String message) =>
    RegExp(r'\{(\w+)').allMatches(message).map((m) => m.group(1)!).toSet();

void main() {
  group('ARB files', () {
    final en = _arb('en');
    final es = _arb('es');

    test('have the same keys and no empty message', () {
      expect(_messageKeys(es), _messageKeys(en));
      for (final arb in [en, es]) {
        for (final k in _messageKeys(arb)) {
          expect(arb[k], isA<String>(), reason: k);
          expect((arb[k]! as String).trim(), isNotEmpty, reason: k);
        }
      }
    });

    test('use the same placeholders in both languages', () {
      for (final k in _messageKeys(en)) {
        expect(
          _placeholders(es[k]! as String),
          _placeholders(en[k]! as String),
          reason: k,
        );
      }
    });

    test('the Spanish file is a translation, not a copy', () {
      final same = _messageKeys(en).where((k) => en[k] == es[k]).toList();
      expect(same.length, lessThan(_messageKeys(en).length ~/ 10));
    });
  });

  test('every registered command has a label and an icon in both '
      'languages', () {
    final c = makeController();
    ensurePageCommands(c);
    final icons = CommandUi.iconIds.toSet();
    for (final locale in ['en', 'es']) {
      final l = l10nOf(locale);
      for (final command in c.commands.all) {
        final id = command.id;
        expect(commandLabelOf(l, id), isNotNull, reason: '$locale $id');
        expect(CommandUi.label(l, id), isNot(id), reason: '$locale $id');
      }
    }
    for (final command in c.commands.all) {
      expect(icons, contains(command.id));
    }
  });

  test('every standard library and shape has a name in both languages', () {
    for (final locale in ['en', 'es']) {
      final l = l10nOf(locale);
      for (final lib in StandardShapes.libraries) {
        expect(libraryNameOf(l, lib.id), isNotNull, reason: lib.id);
        for (final def in lib.shapes) {
          expect(shapeNameOf(l, def.id), isNotNull, reason: def.id);
        }
      }
    }
    expect(shapeNameOf(l10nOf('es'), 'basic.rect'), 'Rectángulo');
  });

  group('sources', () {
    final files = Directory('lib/src')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.contains('generated'))
        .where((f) => !f.path.endsWith('l10n_lookup.dart'))
        .toList();

    test('contain no visible string literal', () {
      final visible = RegExp(
        r'''(Text\(\s*|tooltip:\s*|semanticLabel:\s*|hintText:\s*|label:\s*Text\(\s*)['"]''',
      );
      for (final f in files) {
        final src = f.readAsStringSync();
        expect(visible.hasMatch(src), isFalse, reason: f.path);
      }
    });

    test('spell no prop key as a string literal', () {
      final keys = const [
        K.x,
        K.y,
        K.w,
        K.h,
        K.rot,
        K.flipH,
        K.flipV,
        K.opacity,
        K.locked,
        K.bg,
        K.grid,
        K.gridSize,
        K.snap,
        K.shape,
        K.params,
        K.fill,
        K.stroke,
        K.strokeW,
        K.dash,
        K.shadow,
        K.text,
        K.font,
        K.fontSize,
        K.tColor,
        K.bold,
        K.italic,
        K.underline,
        K.strike,
        K.tAlign,
        K.tVAlign,
        K.tPad,
        K.tFit,
        K.route,
        K.startMarker,
        K.endMarker,
        K.brush,
        K.color,
        K.size,
      ].join('|');
      final literal = RegExp("['\"]($keys)['\"]\\s*:");
      for (final f in files) {
        if (f.path.endsWith('tool_args.dart')) continue;
        final src = f.readAsStringSync();
        expect(literal.firstMatch(src)?.group(0), isNull, reason: f.path);
      }
    });

    test('never name the product', () {
      for (final locale in ['en', 'es']) {
        final arb = _arb(locale);
        for (final k in _messageKeys(arb)) {
          expect((arb[k]! as String).contains('Boards'), isFalse, reason: k);
        }
      }
    });
  });
}
