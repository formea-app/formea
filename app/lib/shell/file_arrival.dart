library;

import 'dart:async';

import '../platform/file_dialogs.dart';
import '../platform/opened_files.dart';
import 'notices.dart';
import 'shell_controller.dart';
import 'web_arrival.dart' show until;

void Function() listenToOpenedFiles(ShellController shell) {
  final services = shell.services;
  Future<void> turn = Future.value();
  var stopped = false;

  Future<bool> open(OpenedFile file) async {
    await until(
      services.settings,
      () => !services.welcome.shouldShow(services.settings.value),
    );
    if (stopped) return false;
    if (file.path case final path?) return await shell.openPath(path) != null;
    final bytes = file.bytes;
    if (bytes == null) {
      shell.notify(OpenFailedNotice(OpenProblem.unreadable, file.name));
      return false;
    }
    final picked = PickedFile(name: file.name, bytes: bytes);
    return await shell.openPicked(picked) != null;
  }

  final stop = openedFiles((file) {
    final done = turn.then((_) => open(file));
    turn = done.then((_) {}, onError: (Object _) {});
    return done;
  });
  return () {
    stopped = true;
    stop();
  };
}
