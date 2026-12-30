library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart' show SelectableText;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import '../session/document_session.dart';
import '../session/renderer.dart';
import 'text_recognizer.dart';

typedef CopyText = Future<void> Function(String text);

Future<void> _systemCopy(String text) =>
    Clipboard.setData(ClipboardData(text: text));

List<String> _languagesFor(BuildContext context) =>
    readingLanguages(Localizations.localeOf(context).toLanguageTag());

List<String> readingLanguages(String own) {
  final tag = own.replaceAll('_', '-');
  final first = switch (tag) {
    'zh' || 'zh-CN' => 'zh-Hans',
    _ => tag,
  };
  final base = first.split('-').first;
  return [
    first,
    for (final other in const ['es', 'en'])
      if (other != base) other,
  ];
}

Future<List<RecognizedLine>?> readPageLines(
  DocumentSession session,
  DocumentRenderer renderer,
  TextRecognizer recognizer, {
  List<String> languages = const [],
}) async {
  final png = await renderer.contentPng(session.controller, session.images);
  if (png == null) return const [];
  return recognizer.recognize(png, languages: languages);
}

Future<String?> readPageText(
  DocumentSession session,
  DocumentRenderer renderer,
  TextRecognizer recognizer, {
  List<String> languages = const [],
}) async {
  final lines = await readPageLines(
    session,
    renderer,
    recognizer,
    languages: languages,
  );
  return lines == null ? null : readingOrderText(lines);
}

Future<void> showPageTextSheet(
  BuildContext context, {
  required DocumentSession session,
  required DocumentRenderer renderer,
  required TextRecognizer recognizer,
  CopyText copy = _systemCopy,
}) => showBoardSheet<void>(
  context: context,
  builder: (context) => PageTextSheet(
    session: session,
    renderer: renderer,
    recognizer: recognizer,
    copy: copy,
  ),
);

class PageTextSheet extends StatefulWidget {
  const PageTextSheet({
    super.key,
    required this.session,
    required this.renderer,
    required this.recognizer,
    this.copy = _systemCopy,
  });

  final DocumentSession session;

  final DocumentRenderer renderer;

  final TextRecognizer recognizer;

  final CopyText copy;

  @override
  State<PageTextSheet> createState() => _PageTextSheetState();
}

class _PageTextSheetState extends State<PageTextSheet> {
  bool _busy = true;

  String? _text;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      unawaited(_read());
    }
  }

  Future<void> _read() async {
    setState(() => _busy = true);
    final languages = _languagesFor(context);
    String? text;
    try {
      text = await readPageText(
        widget.session,
        widget.renderer,
        widget.recognizer,
        languages: languages,
      );
    } on Object {
      text = null;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _text = text;
    });
  }

  Future<void> _copy() async {
    final text = _text;
    if (text == null || text.isEmpty) return;
    final l = AppL10n.of(context);
    final host = BoardNoticeHost.of(context);
    await widget.copy(text);
    if (!mounted) return;
    closeRouteOf(context);
    unawaited(host.show(message: l.pageTextCopied, icon: LucideIcons.copy));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final text = _text;
    final Widget body;
    if (_busy) {
      body = Center(
        key: const ValueKey('pageText:busy'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CupertinoActivityIndicator(),
            const SizedBox(height: BoardSpace.s),
            Text(
              l.pageTextReading,
              style: type.subhead.copyWith(color: t.textMuted),
            ),
          ],
        ),
      );
    } else if (text == null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.pageTextFailed,
              textAlign: TextAlign.center,
              style: type.subhead.copyWith(color: t.textMuted),
            ),
            const SizedBox(height: BoardSpace.m),
            BoardButton(
              key: const ValueKey('pageText:retry'),
              label: l.pageTextRetry,
              style: BoardButtonStyle.tinted,
              onPressed: () => unawaited(_read()),
            ),
          ],
        ),
      );
    } else if (text.isEmpty) {
      body = Center(
        child: Text(
          l.pageTextEmpty,
          key: const ValueKey('pageText:empty'),
          textAlign: TextAlign.center,
          style: type.subhead.copyWith(color: t.textMuted),
        ),
      );
    } else {
      body = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: BoardSpace.s),
        child: SelectableText(
          text,
          key: const ValueKey('pageText:text'),
          style: type.body.copyWith(color: t.text),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.l,
        0,
        BoardSpace.l,
        BoardSpace.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: l.pageTextTitle,
            onClose: () => closeRouteOf(context),
          ),
          Expanded(child: body),
          if (!_busy && text != null && text.isNotEmpty) ...[
            const SizedBox(height: BoardSpace.s),
            Text(
              l.pageTextHint,
              textAlign: TextAlign.center,
              style: type.footnote.copyWith(color: t.textMuted),
            ),
            const SizedBox(height: BoardSpace.s),
            BoardButton(
              key: const ValueKey('pageText:copy'),
              label: l.pageTextCopy,
              icon: LucideIcons.copy,
              expand: true,
              onPressed: () => unawaited(_copy()),
            ),
          ],
        ],
      ),
    );
  }
}
