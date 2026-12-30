library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart' show pasteHereCommand;

import '../pdf/pdf_dialogs.dart';
import '../platform/file_dialogs.dart';
import '../session/document_session.dart';
import 'command_ids.dart';
import 'shell_controller.dart';

const Set<String> globalShellCommands = {
  ShellCommand.newDocument,
  ShellCommand.open,
  ShellCommand.openRecent,
  ShellCommand.importDrawio,
  ShellCommand.importPdf,
  ShellCommand.home,
  ShellCommand.showDocument,
  ShellCommand.settings,
  ShellCommand.about,
};

void _later(Future<Object?> Function() action) => unawaited(action());

bool runGlobalShellCommand(ShellController shell, String id, Object? argument) {
  switch (id) {
    case ShellCommand.newDocument:
      _later(
        () => shell.createDocument(
          profile: argument == null ? null : BoardProfile.fromId(argument),
        ),
      );
    case ShellCommand.open:
      _later(shell.openFile);
    case ShellCommand.openRecent:
      if (argument is String) _later(() => shell.openPath(argument));
    case ShellCommand.importDrawio:
      _later(shell.importDrawio);
    case ShellCommand.importPdf:
      _later(shell.importPdf);
    case ShellCommand.home:
      shell.activate(null);
    case ShellCommand.showDocument:
      final list = shell.sessions;
      if (argument is int && argument >= 0 && argument < list.length) {
        shell.activate(list[argument]);
      }
    case ShellCommand.settings:
      final p = shell.prompts;
      if (p != null) _later(p.showSettings);
    case ShellCommand.about:
      shell.prompts?.showAbout();
    default:
      return false;
  }
  return true;
}

void registerShellCommands(DocumentSession session, ShellController shell) {
  final r = session.controller.commands;
  bool always(EditorController c) => true;
  bool open(EditorController c) => !session.isClosed;
  void add(
    String id,
    void Function(Object? argument) run, {
    bool Function(EditorController c)? enabled,
    bool Function(EditorController c)? checked,
  }) => r.register(
    Command(
      id: id,
      isEnabled: (c) => shell.mayRun(id) && (enabled ?? always)(c),
      isChecked: checked,
      run: (_, a) => run(a),
    ),
  );
  const later = _later;

  for (final id in globalShellCommands) {
    add(id, (a) => runGlobalShellCommand(shell, id, a));
  }
  add(
    ShellCommand.save,
    (_) => later(() => shell.save(session)),
    enabled: open,
  );
  add(
    ShellCommand.saveAs,
    (_) => later(() => shell.saveAs(session)),
    enabled: open,
  );
  add(
    ShellCommand.versions,
    (_) => later(() => shell.showVersionsOf(session)),
    enabled: (c) => open(c) && shell.keepsVersions(session),
  );
  add(
    ShellCommand.close,
    (_) => later(() => shell.close(session)),
    enabled: open,
  );
  add(
    ShellCommand.exportPng,
    (_) => later(() => shell.export(session, FileKind.png)),
  );
  add(
    ShellCommand.exportSvg,
    (_) => later(() => shell.export(session, FileKind.svg)),
  );
  add(
    ShellCommand.exportPdf,
    (_) => later(() => shell.export(session, FileKind.pdf)),
  );
  add(
    ShellCommand.exportDrawio,
    (_) => later(() => shell.export(session, FileKind.drawio)),
  );
  if (shell.offersVideo) {
    add(
      ShellCommand.exportVideo,
      (_) => later(() => shell.exportVideo(session)),
      enabled: open,
    );
  }
  add(
    ShellCommand.present,
    (_) =>
        shell.isPresenting ? shell.leavePresenting() : shell.present(session),
    enabled: open,
    checked: (_) => shell.isPresenting,
  );
  add(ShellCommand.find, (_) => session.find.open(), enabled: open);
  add(
    ShellCommand.insertImage,
    (_) => later(() => shell.insertImages(session)),
  );
  add(
    ShellCommand.insertMermaid,
    (_) => later(() => shell.insertMermaid(session)),
    enabled: (_) => shell.canInsertMermaid(session),
  );
  if (shell.services.dialogs is PdfDialogs) {
    add(
      ShellCommand.insertPdfPages,
      (_) => later(() => shell.insertPdfPages(session)),
      enabled: (_) => shell.canInsertSheets(session),
    );
  }
  add(
    ShellCommand.insertPicturePages,
    (_) => later(() => shell.insertPicturePages(session)),
    enabled: (_) => shell.canInsertSheets(session),
  );
  if (shell.offersAi) {
    add(
      ShellCommand.aiCreate,
      (_) => later(() => shell.createWithAi(session)),
      enabled: (_) => shell.canCreateWithAi(session),
    );
    add(
      ShellCommand.aiOrganize,
      (_) => later(() => shell.organizeWithAi(session)),
      enabled: (_) => shell.canOrganizeWithAi(session),
    );
    add(
      ShellCommand.aiComplete,
      (_) => later(() => shell.completeWithAi(session)),
      enabled: (_) => shell.canCompleteWithAi(session),
    );
    add(
      ShellCommand.aiShape,
      (_) => later(() => shell.createShapeWithAi(session.controller)),
    );
  }

  r.register(
    Command(
      id: pasteHereCommand,
      isEnabled: always,
      run: (c, a) =>
          later(() => shell.paste(session, at: a is Vec2 ? a : null)),
    ),
  );

  r.register(
    Command(
      id: 'edit.paste',
      isEnabled: (_) => shell.mayRun('edit.paste'),
      run: (c, a) {
        final payload = switch (a) {
          final ClipboardPayload p => p,
          final String s => ClipboardPayload.tryParse(s),
          _ => null,
        };
        if (payload != null) {
          c.paste(payload);
        } else {
          later(() => shell.paste(session));
        }
      },
    ),
  );
}
