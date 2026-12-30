library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';

import '../editor_builder.dart';
import '../inspector/page_settings.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/context_menu.dart';
import '../notebook/add_page_sheet.dart';
import '../notebook/page_navigator.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../touch/chrome_scope.dart';
import '../touch/insert_menu.dart';
import '../touch/quick_insert.dart';
import '../touch/touch_menu.dart';
import '../widgets/popover.dart';

final class WorkspaceServices {
  WorkspaceServices({
    required this.canvasKey,
    required this.controller,
    required this.clipboardHasContent,
    this.assetImages,
    this.backdrops,
  });

  final GlobalKey canvasKey;

  final EditorController Function() controller;

  final bool Function()? Function() clipboardHasContent;

  final AssetImages? Function()? assetImages;

  final PageBackdrops? Function()? backdrops;

  bool hasClipboard() {
    final host = clipboardHasContent();
    if (host != null) return host();
    final payload = controller().copiedPayload;
    return payload != null && !payload.isEmpty;
  }

  Rect globalRectAt(Vec2 screen) {
    final box = canvasKey.currentContext?.findRenderObject();
    final local = Offset(screen.x, screen.y);
    final global = box is RenderBox && box.attached
        ? box.localToGlobal(local)
        : local;
    return Rect.fromCircle(center: global, radius: 24);
  }

  void showContextMenu(ContextMenuRequest request) {
    final slot = canvasKey.currentContext;
    final box = slot?.findRenderObject();
    if (slot == null || box is! RenderBox || !box.attached) return;
    final global = box.localToGlobal(
      Offset(request.screenPosition.x, request.screenPosition.y),
    );
    final c = controller();
    if (BoardDensity.of(slot).isTouch) {
      unawaited(
        showTouchContextMenu(
          context: slot,
          controller: c,
          request: request,
          globalPosition: global,
          hasClipboard: hasClipboard(),
        ),
      );
    } else {
      unawaited(
        showBoardContextMenu(
          context: slot,
          controller: c,
          request: request,
          globalPosition: global,
        ),
      );
    }
  }

  Future<void> answerQuickInsert(QuickInsertRequest request) async {
    final c = controller();
    final slot = canvasKey.currentContext;
    if (slot == null) {
      c.cancelQuickInsert();
      return;
    }
    final id = await showQuickInsertPicker(
      slot,
      c,
      anchor: globalRectAt(request.screenPosition),
      beside: request.from,
    );
    if (id == null) {
      c.cancelQuickInsert();
    } else {
      c.completeQuickInsert(id);
    }
  }

  void chooseShape(Vec2? at) {
    final slot = canvasKey.currentContext;
    if (slot == null) return;
    final c = controller();
    final screen = c.camera.toScreen(at ?? c.visibleCenter);
    unawaited(
      pickAndInsertShape(slot, c, anchor: globalRectAt(screen), at: at),
    );
  }

  void openInsert(BuildContext buttonContext) => unawaited(
    showInsertMenu(
      buttonContext,
      controller(),
      anchor: anchorRectOf(buttonContext),
    ),
  );

  void openAddPage(BuildContext anchorContext) => unawaited(
    showAddPageSheet(
      anchorContext,
      controller(),
      anchor: anchorRectOf(anchorContext),
    ),
  );

  void openPages(BuildContext anchorContext) => unawaited(
    showPageNavigator(
      anchorContext,
      controller(),
      anchor: anchorRectOf(anchorContext),
      images: assetImages?.call(),
      backdrops: backdrops?.call(),
    ),
  );

  void openPageSettings() {
    final slot = canvasKey.currentContext;
    if (slot == null) return;
    final c = controller();
    final box = slot.findRenderObject();
    final anchor = box is RenderBox && box.attached
        ? box.localToGlobal(Offset(box.size.width - 48, 0)) & const Size(44, 1)
        : Rect.zero;
    unawaited(
      showAdaptiveSurface<void>(
        context: slot,
        anchor: anchor,
        padding: EdgeInsets.zero,
        title: BoardL10n.of(slot).pageSettingsTitle,
        builder: (sheetContext, inSheet) => SizedBox(
          width: inSheet ? double.infinity : BoardMetrics.inspectorWidth,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.l,
              0,
              BoardSpace.l,
              BoardSpace.l,
            ),
            child: EditorBuilder(
              controller: c,
              flags:
                  EditorChange.document |
                  EditorChange.page |
                  EditorChange.settings,
              builder: (context, c, _) => PageSettings(controller: c),
            ),
          ),
        ),
      ),
    );
  }
}
