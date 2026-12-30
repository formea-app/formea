part of 'video_export_sheet.dart';

extension _Stages on _VideoExportSheetState {
  List<Widget> _progress(AppL10n l) {
    final job = _job;
    return [
      if (job != null)
        ValueListenableBuilder<double>(
          valueListenable: job.progress,
          builder: (context, value, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Bar(value: value),
              const SizedBox(height: BoardSpace.s),
              _Caption(
                l.videoWorking((value * 100).floor()),
                key: const ValueKey('video:progress'),
              ),
            ],
          ),
        ),
      const SizedBox(height: BoardSpace.m),
      BoardButton(
        key: const ValueKey('video:cancel'),
        label: l.dialogCancel,
        style: BoardButtonStyle.gray,
        expand: true,
        onPressed: () => _job?.cancel(),
      ),
    ];
  }

  List<Widget> _finished(AppL10n l) => [
    _Caption(l.videoDone, key: const ValueKey('video:done')),
    const SizedBox(height: BoardSpace.m),
    BoardButton(
      key: const ValueKey('video:deliver'),
      label: _setup.savesWithPanel ? l.videoSave : l.videoShare,
      icon: _setup.savesWithPanel ? LucideIcons.download : LucideIcons.share,
      expand: true,
      onPressed: () => unawaited(_deliver()),
    ),
    if (!_setup.savesWithPanel) ...[
      const SizedBox(height: BoardSpace.xs),
      _Caption(l.videoKeepEditing, key: const ValueKey('video:keep')),
    ],
    if (_setup.saveToPhotos != null) ...[
      const SizedBox(height: BoardSpace.s),
      BoardButton(
        key: const ValueKey('video:photos'),
        label: l.videoSaveToPhotos,
        icon: LucideIcons.images,
        style: BoardButtonStyle.tinted,
        expand: true,
        onPressed: () => unawaited(_saveToPhotos()),
      ),
    ],
    Center(
      child: BoardButton(
        key: const ValueKey('video:again'),
        label: l.videoAgain,
        style: BoardButtonStyle.plain,
        size: BoardButtonSize.medium,
        onPressed: _choose,
      ),
    ),
  ];

  List<Widget> _failed(AppL10n l) => [
    _Caption(l.videoFailed, key: const ValueKey('video:failed')),
    const SizedBox(height: BoardSpace.m),
    BoardButton(
      key: const ValueKey('video:retry'),
      label: l.videoRetry,
      style: BoardButtonStyle.tinted,
      expand: true,
      onPressed: _choose,
    ),
  ];
}
