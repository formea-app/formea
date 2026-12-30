library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';

class BackToContent extends StatefulWidget {
  const BackToContent({super.key, required this.controller});

  final EditorController controller;

  static const double margin = 12;

  @override
  State<BackToContent> createState() => _BackToContentState();
}

class _BackToContentState extends State<BackToContent> {
  NodeId? _seen;

  bool _isLost(EditorController c) {
    if (c.strip != null || c.textEdit != null) return false;
    if (c.viewportSize.x <= 0 || c.viewportSize.y <= 0) return false;
    final scene = c.scene;
    final view = c.visibleRect.inflate(-BackToContent.margin * c.pixel);
    if (_seen case final NodeId id
        when c.document.pageOf(id)?.id == c.pageId &&
            !c.document.isHidden(id) &&
            scene.boundsOf(id).overlaps(view)) {
      return false;
    }
    _seen = scene.nodesInRect(c.pageId, view).firstOrNull;
    if (_seen != null) return false;
    return [
      for (final layer in c.document.childrenOf(c.pageId))
        for (final node in c.document.childrenOf(layer.id)) node.id,
    ].any((id) => !c.document.isHidden(id));
  }

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: widget.controller,
    flags:
        EditorChange.camera |
        EditorChange.page |
        EditorChange.document |
        EditorChange.textEdit,
    builder: (context, c, _) {
      if (!_isLost(c)) return const SizedBox.shrink();
      final l = BoardL10n.of(context);
      final color = BoardTheme.of(context).text;
      return GlassCapsule(
        children: [
          Flexible(
            child: ChromeButton(
              key: const ValueKey('canvas:backToContent'),
              tooltip: l.backToContent,
              fitContent: true,
              onPressed: () => c.run('view.zoomToFit'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: BoardSpace.xs,
                  children: [
                    Icon(LucideIcons.locateFixed, size: 16, color: color),
                    Flexible(
                      child: Text(
                        l.backToContent,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BoardType.of(context).subhead.copyWith(
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
