library;

import 'dart:async';
import 'dart:typed_data';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/generated/app_l10n.dart';
import '../session/document_session.dart';
import '../storage/document_source.dart';
import '../storage/library_store.dart';
import 'shell_controller.dart';

Future<void> showVersionsSheet(
  BuildContext context,
  ShellController shell,
  DocumentSession session,
) => showBoardSheet<void>(
  context: context,
  builder: (_) => VersionsSheet(shell: shell, session: session),
);

enum _Choice { cancel, copy, restore }

class VersionsSheet extends StatefulWidget {
  const VersionsSheet({super.key, required this.shell, required this.session});

  final ShellController shell;

  final DocumentSession session;

  @override
  State<VersionsSheet> createState() => _VersionsSheetState();
}

class _VersionsSheetState extends State<VersionsSheet> {
  List<DocumentVersion>? _versions;
  final Map<DateTime, Uint8List?> _pictures = {};
  bool _busy = false;

  LibraryStore get _library => widget.shell.services.library;
  String get _id => (widget.session.source as LibrarySource).id;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    var list = const <DocumentVersion>[];
    try {
      list = await _library.versionsOf(_id);
    } on Object {}
    if (!mounted) return;
    setState(() => _versions = list);
    for (final v in list) {
      Uint8List? picture;
      try {
        picture = await _library.versionPreview(_id, v.at);
      } on Object {}
      if (!mounted) return;
      setState(() => _pictures[v.at] = picture);
    }
  }

  Future<void> _choose(DocumentVersion v, String when) async {
    if (_busy) return;
    final l = AppL10n.of(context);
    final choice = await showBoardAlert<_Choice>(
      context: context,
      title: when,
      message: l.versionRestoreMessage,
      actions: [
        BoardAlertAction(
          label: l.versionRestore,
          value: _Choice.restore,
          isDefault: true,
        ),
        BoardAlertAction(label: l.versionOpenCopy, value: _Choice.copy),
        BoardAlertAction(
          label: BoardL10n.of(context).cancelLabel,
          value: _Choice.cancel,
          isCancel: true,
        ),
      ],
    );
    if (choice == null || choice == _Choice.cancel || !mounted) return;
    setState(() => _busy = true);
    final done = choice == _Choice.copy
        ? await widget.shell.openVersionAsCopy(widget.session, v) != null
        : await widget.shell.restoreVersion(widget.session, v);
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) closeRouteOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final versions = _versions;
    final now = widget.shell.services.env.clock.now();
    String day(DateTime at) => at.year == now.year
        ? DateFormat.MMMMd(l.localeName).format(at)
        : DateFormat.yMMMMd(l.localeName).format(at);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(
          title: l.cmdVersions,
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
              if (versions != null && versions.isEmpty)
                GroupedFooter(l.versionsEmpty)
              else if (versions != null)
                for (final (i, group) in _byDay(versions).indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : BoardSpace.l),
                    child: GroupedSection(
                      header: day(group.first.at),
                      children: [
                        for (final v in group)
                          _VersionRow(
                            key: ValueKey(
                              'version:${v.at.millisecondsSinceEpoch}',
                            ),
                            time: DateFormat.jm(l.localeName).format(v.at),
                            pages: l.versionPages(v.pages),
                            picture: _pictures[v.at],
                            onTap: () => unawaited(
                              _choose(
                                v,
                                '${day(v.at)}, '
                                '${DateFormat.jm(l.localeName).format(v.at)}',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              if (versions != null) GroupedFooter(l.versionsFooter),
            ],
          ),
        ),
      ],
    );
  }

  static List<List<DocumentVersion>> _byDay(List<DocumentVersion> all) {
    final out = <List<DocumentVersion>>[];
    for (final v in all) {
      final last = out.lastOrNull?.first.at;
      if (last != null && DateUtils.isSameDay(last, v.at)) {
        out.last.add(v);
      } else {
        out.add([v]);
      }
    }
    return out;
  }
}

class _VersionRow extends StatelessWidget {
  const _VersionRow({
    super.key,
    required this.time,
    required this.pages,
    required this.picture,
    required this.onTap,
  });

  final String time;
  final String pages;
  final Uint8List? picture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final picture = this.picture;
    return BoardPressable(
      onPressed: onTap,
      effect: PressEffect.fill,
      hover: true,
      semanticLabel: '$time, $pages',
      child: Padding(
        padding: const EdgeInsets.all(BoardSpace.m),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 48,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: t.border),
              ),
              child: picture == null
                  ? null
                  : Image.memory(
                      picture,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox(),
                    ),
            ),
            const SizedBox(width: BoardSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(time, style: type.body.copyWith(color: t.text)),
                  Text(
                    pages,
                    style: type.footnote.copyWith(color: t.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
