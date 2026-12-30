library;

import 'dart:async';

import 'shell_controller.dart';

bool handleSystemBack(ShellController shell) {
  final session = shell.active;
  if (session == null) return false;
  if (shell.isPresenting) {
    unawaited(shell.leavePresenting());
    return true;
  }
  final c = session.controller;
  if (c.textEdit != null) {
    c.commitTextEdit();
  } else if (session.find.isOpen) {
    session.find.close();
  } else if (c.selection.isNotEmpty) {
    c.clearSelection();
  } else {
    shell.activate(null);
  }
  return true;
}
