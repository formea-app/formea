import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupBoardL10n(const Locale('en'));
  final es = lookupBoardL10n(const Locale('es'));

  void named(
    String what,
    Iterable<String> ids,
    String Function(BoardL10n l, String id) name,
  ) {
    for (final l in [en, es]) {
      final names = <String>{};
      for (final id in ids) {
        final n = name(l, id);
        expect(n.trim(), isNotEmpty, reason: '$what $id');
        if (n == id) {
          expect(
            RegExp(r'^a\d$').hasMatch(id),
            isTrue,
            reason: '$what $id has no name',
          );
        }
        expect(names.add(n), isTrue, reason: '$what $id: "$n" is taken');
      }
    }
  }

  test('every template, group, colour, size and cover has a name', () {
    named('template', [
      for (final t in PaperTemplates.all) t.id,
    ], paperTemplateName);
    named('template group', PaperTemplates.groups, paperGroupName);
    named('paper colour', [
      for (final p in PaperColors.all) p.id,
    ], paperColorName);
    named('size', [for (final s in PaperSize.all) s.id], paperSizeName);
    named('cover', [for (final d in CoverDesigns.all) d.id], coverName);
    named('cover group', CoverDesigns.groups, coverGroupName);
  });

  test('Spanish names are not the English ones, but for shared words', () {
    expect(paperTemplateName(es, 'ruled.wide'), 'Rayado ancho');
    expect(paperTemplateName(es, 'week'), 'Semana');
    var differ = 0;
    for (final t in PaperTemplates.all) {
      if (paperTemplateName(en, t.id) != paperTemplateName(es, t.id)) differ++;
    }
    expect(differ, greaterThan(PaperTemplates.all.length - 2));
  });

  test('an unknown id returns the id', () {
    for (final l in [en, es]) {
      expect(paperTemplateName(l, 'x.new'), 'x.new');
      expect(paperGroupName(l, 'x'), 'x');
      expect(paperColorName(l, 'x'), 'x');
      expect(paperSizeName(l, 'x'), 'x');
      expect(coverName(l, 'x'), 'x');
      expect(coverGroupName(l, 'x'), 'x');
    }
  });

  test('both ARB files carry every key, short enough for a picker', () {
    Map<String, Object?> read(String lang) =>
        jsonDecode(File('lib/src/l10n/board_$lang.arb').readAsStringSync())
            as Map<String, Object?>;
    final enArb = read('en'), esArb = read('es');
    final keys = enArb.keys.where(
      (k) => RegExp(
        r'^(paper|paperGroup|paperColor|paperSize|cover|coverGroup)_',
      ).hasMatch(k),
    );
    expect(keys.length, 50);
    for (final k in keys) {
      expect(esArb[k], isA<String>(), reason: k);
      for (final v in [enArb[k]! as String, esArb[k]! as String]) {
        expect(v.length, lessThanOrEqualTo(24), reason: '$k: "$v"');
      }
    }
  });
}
