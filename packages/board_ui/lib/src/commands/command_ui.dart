library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../l10n/l10n_lookup.dart';
import 'page_file_commands.dart';

abstract final class CommandUi {
  static String label(BoardL10n l, String id) => commandLabelOf(l, id) ?? id;

  static IconData? icon(String id) => _icons[id];

  static Iterable<String> get iconIds => _icons.keys;

  static String? chordOf(
    EditorController controller,
    String id, {
    Object? argument,
  }) {
    for (final e in controller.shortcuts.bindings.entries) {
      final b = e.value;
      if (b.commandId != id) continue;
      if (argument != null && b.argument != argument) continue;
      return e.key;
    }
    return null;
  }

  static String formatChord(
    String chord,
    BoardL10n l, {
    TargetPlatform? platform,
  }) {
    final p = platform ?? defaultTargetPlatform;
    final apple = p == TargetPlatform.macOS || p == TargetPlatform.iOS;
    var rest = chord;
    var primary = false, shift = false, alt = false;
    while (true) {
      if (rest.startsWith('primary+') && rest.length > 8) {
        primary = true;
        rest = rest.substring(8);
      } else if (rest.startsWith('shift+') && rest.length > 6) {
        shift = true;
        rest = rest.substring(6);
      } else if (rest.startsWith('alt+') && rest.length > 4) {
        alt = true;
        rest = rest.substring(4);
      } else {
        break;
      }
    }
    final key = _keyName(rest, l, apple: apple);
    if (apple) {
      return '${alt ? '⌥' : ''}${shift ? '⇧' : ''}${primary ? '⌘' : ''}$key';
    }
    return [
      if (primary) l.modCtrl,
      if (shift) l.modShift,
      if (alt) l.modAlt,
      key,
    ].join('+');
  }

  static String? shortcut(
    EditorController controller,
    String id,
    BoardL10n l, {
    Object? argument,
    TargetPlatform? platform,
  }) {
    final chord = chordOf(controller, id, argument: argument);
    return chord == null ? null : formatChord(chord, l, platform: platform);
  }

  static String tooltip(
    EditorController controller,
    String id,
    BoardL10n l, {
    String? label,
    Object? argument,
    TargetPlatform? platform,
  }) {
    final text = label ?? CommandUi.label(l, id);
    final keys = shortcut(
      controller,
      id,
      l,
      argument: argument,
      platform: platform,
    );
    return keys == null ? text : l.tooltipWithShortcut(text, keys);
  }

  static String _keyName(String key, BoardL10n l, {required bool apple}) =>
      switch (key) {
        'Delete' => apple ? '⌦' : l.keyDelete,
        'Backspace' => apple ? '⌫' : l.keyBackspace,
        'Escape' => l.keyEscape,
        'Enter' => apple ? '↩' : l.keyEnter,
        'Space' => l.keySpace,
        'Tab' => l.keyTab,
        'ArrowLeft' => '←',
        'ArrowRight' => '→',
        'ArrowUp' => '↑',
        'ArrowDown' => '↓',
        _ => key.length == 1 ? key.toUpperCase() : key,
      };

  static const Map<String, IconData> _icons = {
    'edit.undo': LucideIcons.undo2,
    'edit.redo': LucideIcons.redo2,
    'edit.cut': LucideIcons.scissors,
    'edit.copy': LucideIcons.copy,
    'edit.paste': LucideIcons.clipboardPaste,
    'edit.duplicate': LucideIcons.copyPlus,
    'edit.delete': LucideIcons.trash2,
    'edit.selectAll': LucideIcons.squareDashedMousePointer,
    'edit.deselect': LucideIcons.x,
    'edit.selectParent': LucideIcons.chevronUp,
    'edit.editText': LucideIcons.textCursorInput,
    'edit.pasteHere': LucideIcons.clipboardPaste,
    'edit.selectSameKind': LucideIcons.copyCheck,
    'edit.addLink': LucideIcons.link,
    'edit.openLink': LucideIcons.externalLink,
    'view.zoomTo50': LucideIcons.zoomOut,
    'view.zoomTo200': LucideIcons.zoomIn,
    'insert.shape': LucideIcons.shapes,
    'insert.sticky': LucideIcons.stickyNote,
    'insert.text': LucideIcons.type,
    'insert.line': LucideIcons.minus,
    'insert.arrow': LucideIcons.moveUpRight,
    'insert.connector': LucideIcons.spline,
    'insert.image': LucideIcons.image,
    'arrange.bringForward': LucideIcons.arrowUp,
    'arrange.bringToFront': LucideIcons.bringToFront,
    'arrange.sendBackward': LucideIcons.arrowDown,
    'arrange.sendToBack': LucideIcons.sendToBack,
    'arrange.group': LucideIcons.group,
    'arrange.ungroup': LucideIcons.ungroup,
    'arrange.lock': LucideIcons.lock,
    'arrange.unlockAll': LucideIcons.lockOpen,
    'arrange.alignLeft': LucideIcons.alignStartVertical,
    'arrange.alignCenter': LucideIcons.alignCenterVertical,
    'arrange.alignRight': LucideIcons.alignEndVertical,
    'arrange.alignTop': LucideIcons.alignStartHorizontal,
    'arrange.alignMiddle': LucideIcons.alignCenterHorizontal,
    'arrange.alignBottom': LucideIcons.alignEndHorizontal,
    'arrange.distributeH': LucideIcons.alignHorizontalDistributeCenter,
    'arrange.distributeV': LucideIcons.alignVerticalDistributeCenter,
    'arrange.flipH': LucideIcons.flipHorizontal2,
    'arrange.flipV': LucideIcons.flipVertical2,
    'arrange.rotateCW': LucideIcons.rotateCw,
    'arrange.rotateCCW': LucideIcons.rotateCcw,
    'format.bold': LucideIcons.bold,
    'format.italic': LucideIcons.italic,
    'format.underline': LucideIcons.underline,
    'format.strike': LucideIcons.strikethrough,
    'format.bigger': LucideIcons.aArrowUp,
    'format.smaller': LucideIcons.aArrowDown,
    'format.alignLeft': LucideIcons.textAlignStart,
    'format.alignCenter': LucideIcons.textAlignCenter,
    'format.alignRight': LucideIcons.textAlignEnd,
    'format.copyStyle': LucideIcons.paintbrush,
    'format.pasteStyle': LucideIcons.paintBucket,
    'connector.straight': LucideIcons.slash,
    'connector.elbow': LucideIcons.cornerDownRight,
    'connector.curve': LucideIcons.spline,
    'connector.cycleRoute': LucideIcons.route,
    'connector.reverse': LucideIcons.arrowLeftRight,
    'connector.clearWaypoints': LucideIcons.waypoints,
    'view.zoomIn': LucideIcons.zoomIn,
    'view.zoomOut': LucideIcons.zoomOut,
    'view.actualSize': LucideIcons.scan,
    'view.zoomToFit': LucideIcons.maximize,
    'view.zoomToSelection': LucideIcons.scanSearch,
    'view.lockZoom': LucideIcons.lock,
    'view.toggleGrid': LucideIcons.grid3x3,
    'view.toggleSnap': LucideIcons.magnet,
    'view.toggleGuides': LucideIcons.ruler,
    'view.toggleConnectorMode': LucideIcons.cable,
    'tool.select': LucideIcons.mousePointer2,
    'tool.lasso': LucideIcons.lasso,
    'tool.hand': LucideIcons.hand,
    'tool.connector': LucideIcons.spline,
    'tool.wire': LucideIcons.cable,
    'tool.text': LucideIcons.type,
    'tool.pen': LucideIcons.penLine,
    'tool.eraser': LucideIcons.eraser,
    'tool.shape': LucideIcons.square,
    'page.add': LucideIcons.filePlus2,
    addPdfPagesCommand: LucideIcons.fileText,
    addPicturePagesCommand: LucideIcons.image,
    'page.delete': LucideIcons.fileX2,
    'page.clear': LucideIcons.brushCleaning,
    'page.next': LucideIcons.chevronRight,
    'page.previous': LucideIcons.chevronLeft,
    'layer.add': LucideIcons.layers,
    'page.setBackground': LucideIcons.palette,
    'page.setGrid': LucideIcons.grid2x2,
    'page.setGridSize': LucideIcons.ruler,
    'page.duplicate': LucideIcons.copyPlus,
    'page.move': LucideIcons.arrowUpDown,
    'page.rename': LucideIcons.pencil,
    'page.setTitle': LucideIcons.bookmark,
    'page.setPaper': LucideIcons.fileText,
    'page.goTo': LucideIcons.hash,
    'page.goToLinked': LucideIcons.arrowUpRight,
    'view.fitWidth': LucideIcons.moveHorizontal,
    'view.fitPage': LucideIcons.fileScan,
  };
}
