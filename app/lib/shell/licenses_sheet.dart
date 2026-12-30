library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_l10n.dart';

Future<void> showLicensesSheet(BuildContext context) => showBoardSheet<void>(
  context: context,
  startFull: true,
  builder: (context) => const LicensesSheet(),
);

@immutable
final class _Line {
  const _Line.header(this.text) : indent = 0, header = true;
  const _Line.paragraph(this.text, this.indent) : header = false;

  final String text;
  final int indent;
  final bool header;
}

Future<List<_Line>> _collect() async {
  final byPackage = <String, List<LicenseParagraph>>{};
  await for (final entry in LicenseRegistry.licenses) {
    final paragraphs = entry.paragraphs.toList();
    for (final package in entry.packages) {
      (byPackage[package] ??= []).addAll(paragraphs);
    }
  }
  final names = byPackage.keys.toList()..sort();
  return [
    for (final name in names) ...[
      _Line.header(name),
      for (final p in byPackage[name]!)
        _Line.paragraph(
          p.text,
          p.indent == LicenseParagraph.centeredIndent ? 0 : p.indent,
        ),
    ],
  ];
}

class LicensesSheet extends StatefulWidget {
  const LicensesSheet({super.key});

  @override
  State<LicensesSheet> createState() => _LicensesSheetState();
}

class _LicensesSheetState extends State<LicensesSheet> {
  late final Future<List<_Line>> _lines = _collect();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.licensesTitle,
          onClose: () => closeRouteOf(context),
        ),
        Expanded(
          child: FutureBuilder<List<_Line>>(
            future: _lines,
            builder: (context, snapshot) {
              final lines = snapshot.data;
              if (lines == null) {
                return const Center(child: CupertinoActivityIndicator());
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  BoardSpace.l,
                  0,
                  BoardSpace.l,
                  BoardSpace.xl,
                ),
                itemCount: lines.length,
                itemBuilder: (context, i) {
                  final line = lines[i];
                  if (line.header) return GroupedHeader(line.text);
                  return Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: BoardSpace.l * line.indent,
                      bottom: BoardSpace.s,
                    ),
                    child: Text(
                      line.text,
                      style: type.footnote.copyWith(color: t.textMuted),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
