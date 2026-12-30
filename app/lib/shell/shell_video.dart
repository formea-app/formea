part of 'shell_controller.dart';

abstract interface class VideoPrompts {
  Future<void> showVideoExport(DocumentSession session);
}

extension VideoExports on ShellController {
  bool get offersVideo => services.video != null;

  Future<void> exportVideo(DocumentSession session) async {
    if (!offersVideo) return;
    if (prompts case final VideoPrompts video) {
      await video.showVideoExport(session);
    }
  }

  VideoExportSetup? videoSetup(DocumentSession session) {
    final video = services.video;
    if (video == null) return null;
    return VideoExportSetup(
      video: (choices, render) => revealVideoOf(session, choices, render),
      plan: services.plan,
      pageCount: videoPagesOf(session).length,
      encoder: video.encoder,
      outputPath: () => videoOutputPath(session),
      deliver: (path) => deliverVideo(session, path),
      saveToPhotos: video.photos?.saveVideo,
      savesWithPanel: services.dialogs is! TouchFileDialogs,
      frames: video.frames,
    );
  }

  Future<String> videoOutputPath(DocumentSession session) async {
    final video = services.video;
    if (video == null) throw StateError('No video services');
    final folder = paths.join(await video.temporaryDirectory(), 'video');
    for (final old in await services.fs.list(folder)) {
      await services.fs.delete(paths.join(folder, old));
    }
    return paths.join(folder, '${safeFileName(displayTitle(session))}.mp4');
  }

  Future<bool> deliverVideo(DocumentSession session, String path) async {
    final dialogs = services.dialogs;
    try {
      if (dialogs is TouchFileDialogs) {
        return await dialogs.share.shareFile(
          path,
          mimeType: FileKind.mp4.mimeType,
        );
      }
      final bytes = await services.fs.read(path);
      if (bytes == null) {
        notify(const ExportFailedNotice(FileKind.mp4));
        return false;
      }
      final saved = await dialogs.saveExport(
        displayTitle(session),
        bytes,
        FileKind.mp4,
      );
      if (saved) notify(const ExportedNotice(FileKind.mp4));
      return saved;
    } on Object {
      notify(const ExportFailedNotice(FileKind.mp4));
      return false;
    }
  }
}
