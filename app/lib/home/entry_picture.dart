library;

import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_l10n.dart';
import '../storage/library_store.dart';
import 'entry_card.dart' show profileIcon;

class EntryPicture extends StatelessWidget {
  const EntryPicture({
    super.key,
    required this.library,
    required this.entry,
    this.shelf = false,
  });

  final LibraryStore library;

  final LibraryEntry entry;

  final bool shelf;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final cover = entry.cover;
    if (cover != null) {
      final title = (entry.title ?? '').trim();
      final view = CoverView(
        key: ValueKey('entry:cover:${entry.id}'),
        design: cover,
        color: entry.coverColor,
        title: title.isEmpty ? AppL10n.of(context).untitled : title,
      );
      if (shelf) return view;
      return ColoredBox(
        color: t.chromeAlt,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: BoardSpace.s + 2),
          child: Center(child: view),
        ),
      );
    }
    final thumb = _Thumbnail(library: library, entry: entry);
    if (!shelf) {
      return ColoredBox(color: t.chromeAlt, child: thumb);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: t.border),
        boxShadow: t.thumbShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Padding(padding: const EdgeInsets.all(2), child: thumb),
      ),
    );
  }
}

class _Thumbnail extends StatefulWidget {
  const _Thumbnail({required this.library, required this.entry});

  final LibraryStore library;
  final LibraryEntry entry;

  @override
  State<_Thumbnail> createState() => _ThumbnailState();
}

class _ThumbnailState extends State<_Thumbnail> {
  Future<void>? _loading;

  @override
  Widget build(BuildContext context) {
    final bytes = widget.library.cachedPreview(widget.entry.id);
    if (bytes == null && _loading == null && !widget.entry.isTrashed) {
      _loading = widget.library.preview(widget.entry.id).then((b) {
        if (b != null && mounted) setState(() {});
      });
    }
    final fallback = Center(
      child: Icon(
        profileIcon(widget.entry.profile),
        size: 32,
        color: BoardTheme.of(context).textMuted,
      ),
    );
    if (bytes == null) return fallback;
    return ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Image.memory(
        bytes,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
