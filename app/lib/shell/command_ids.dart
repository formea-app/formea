library;

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';

abstract final class ShellCommand {
  static const String newDocument = 'file.new';

  static const String open = 'file.open';

  static const String versions = 'file.versions';

  static const String save = 'file.save';

  static const String saveAs = 'file.saveAs';

  static const String close = 'file.close';

  static const String importDrawio = 'file.importDrawio';

  static const String importPdf = 'file.importPdf';

  static const String openRecent = 'file.openRecent';

  static const String exportPng = 'export.png';

  static const String exportSvg = 'export.svg';

  static const String exportPdf = 'export.pdf';

  static const String exportDrawio = 'export.drawio';

  static const String exportVideo = 'export.video';

  static const String find = 'edit.find';

  static const String present = 'view.present';

  static const String insertImage = 'insert.image';

  static const String insertPdfPages = addPdfPagesCommand;

  static const String insertPicturePages = addPicturePagesCommand;

  static const String home = 'window.home';

  static const String showDocument = 'window.show';

  static const String settings = 'app.settings';

  static const String about = 'help.about';

  static const String insertMermaid = 'insert.mermaid';

  static const String aiCreate = 'ai.create';

  static const String aiOrganize = 'ai.organize';

  static const String aiComplete = 'ai.complete';

  static const String aiShape = 'ai.shape';

  static const List<String> all = [
    newDocument,
    open,
    save,
    saveAs,
    versions,
    close,
    importDrawio,
    importPdf,
    openRecent,
    exportPng,
    exportSvg,
    exportPdf,
    exportDrawio,
    exportVideo,
    find,
    present,
    insertImage,
    insertMermaid,
    insertPdfPages,
    insertPicturePages,
    home,
    showDocument,
    settings,
    about,
    aiCreate,
    aiOrganize,
    aiComplete,
    aiShape,
  ];
}

String commandLabel(BuildContext context, String id, {Object? argument}) {
  final app = AppL10n.of(context);
  final board = BoardL10n.of(context);
  return switch (id) {
    ShellCommand.newDocument => switch (argument) {
      'board' => board.profileBoard,
      'diagram' => board.profileDiagram,
      'sketch' => board.profileSketch,
      'notebook' => board.profileNotebook,
      _ => app.cmdNew,
    },
    ShellCommand.open => app.cmdOpen,
    ShellCommand.save => app.cmdSave,
    ShellCommand.saveAs => app.cmdSaveAs,
    ShellCommand.versions => app.cmdVersions,
    ShellCommand.close => app.cmdClose,
    ShellCommand.importDrawio => app.cmdImportDrawio,
    ShellCommand.importPdf => app.cmdImportPdf,
    ShellCommand.exportPng => 'PNG',
    ShellCommand.exportSvg => 'SVG',
    ShellCommand.exportPdf => 'PDF',
    ShellCommand.exportDrawio => 'draw.io',
    ShellCommand.exportVideo => app.cmdExportVideo,
    ShellCommand.find => app.cmdFind,
    ShellCommand.present => app.cmdPresent,
    ShellCommand.insertImage => app.cmdInsertImage,
    ShellCommand.insertMermaid => app.cmdInsertMermaid,
    ShellCommand.home => app.cmdHome,
    ShellCommand.settings => app.cmdSettings,
    ShellCommand.about => app.cmdAbout(AppBrand.displayName),
    ShellCommand.aiCreate => app.cmdAiCreate,
    ShellCommand.aiOrganize => app.cmdAiOrganize,
    ShellCommand.aiComplete => app.cmdAiComplete,
    ShellCommand.aiShape => '${app.aiShapeTitle}…',
    _ => CommandUi.label(board, id),
  };
}

IconData? commandIcon(String id) => switch (id) {
  ShellCommand.newDocument => LucideIcons.filePlus,
  ShellCommand.open => LucideIcons.folderOpen,
  ShellCommand.save => LucideIcons.save,
  ShellCommand.saveAs => LucideIcons.saveAll,
  ShellCommand.versions => LucideIcons.history,
  ShellCommand.close => LucideIcons.circleX,
  ShellCommand.openRecent => LucideIcons.history,
  ShellCommand.importDrawio => LucideIcons.fileInput,
  ShellCommand.importPdf => LucideIcons.fileUp,
  ShellCommand.exportPng || ShellCommand.exportSvg => LucideIcons.image,
  ShellCommand.exportPdf => LucideIcons.fileText,
  ShellCommand.exportDrawio => LucideIcons.workflow,
  ShellCommand.exportVideo => LucideIcons.clapperboard,
  ShellCommand.find => LucideIcons.search,
  ShellCommand.present => LucideIcons.presentation,
  ShellCommand.home => LucideIcons.house,
  ShellCommand.settings => LucideIcons.settings,
  ShellCommand.about => LucideIcons.info,
  ShellCommand.showDocument => LucideIcons.file,
  ShellCommand.insertMermaid => LucideIcons.workflow,
  ShellCommand.aiCreate => LucideIcons.sparkles,
  ShellCommand.aiOrganize => LucideIcons.listTree,
  ShellCommand.aiComplete => LucideIcons.wandSparkles,
  ShellCommand.aiShape => LucideIcons.shapes,
  _ => CommandUi.icon(id),
};

String profileName(BoardL10n l, BoardProfile profile) => switch (profile) {
  BoardProfile.board => l.profileBoard,
  BoardProfile.diagram => l.profileDiagram,
  BoardProfile.sketch => l.profileSketch,
  BoardProfile.notebook => l.profileNotebook,
};
