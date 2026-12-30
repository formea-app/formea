library;

import 'dart:async';

import 'package:board_core/board_core.dart' show VideoBoard;
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/plan.dart';
import '../plan/plus_sheet.dart';
import 'video_export.dart';
import 'video_options.dart';

part 'video_sheet_choices.dart';
part 'video_sheet_parts.dart';
part 'video_sheet_stages.dart';

Future<void> showVideoExportSheet(
  BuildContext context,
  VideoExportSetup setup,
) => showBoardSheet<void>(
  context: context,
  size: BoardSheetSize.content,
  builder: (_) => VideoExportSheet(setup: setup),
);

enum _Stage { choosing, working, done, failed }

class VideoExportSheet extends StatefulWidget {
  const VideoExportSheet({super.key, required this.setup});

  final VideoExportSetup setup;

  @override
  State<VideoExportSheet> createState() => _VideoExportSheetState();
}

class _VideoExportSheetState extends State<VideoExportSheet>
    with SingleTickerProviderStateMixin {
  VideoChoices _choices = const VideoChoices();

  bool _clean = true;

  bool _toolChosen = false;

  _Stage _stage = _Stage.choosing;
  RevealVideo? _video;
  (VideoChoices, VideoRender)? _videoKey;

  RevealVideo? _made;
  VideoExportJob? _job;
  String? _path;
  String? _note;

  late final AnimationController _clock = AnimationController(vsync: this);
  final ValueNotifier<double> _time = ValueNotifier(0);
  double _seconds = 1;

  VideoExportSetup get _setup => widget.setup;

  bool get _plus => _setup.plan.allows(PlusFeature.videoExport);

  bool _locked(bool needsPlus) => needsPlus && !_plus;

  @override
  void initState() {
    super.initState();
    _clock.addListener(() => _time.value = _clock.value * _seconds);
    _setup.plan.addListener(_onPlan);
  }

  @override
  void dispose() {
    _job?.cancel();
    _setup.plan.removeListener(_onPlan);
    _clock.dispose();
    _time.dispose();
    super.dispose();
  }

  void _onPlan() {
    if (mounted) setState(() {});
  }

  void _set(VideoChoices choices) => setState(() => _choices = choices);

  VideoRender _render(AppL10n l) {
    if (_plus && _clean) return (hd: true, watermark: null, endCard: null);
    final made = l.videoWatermark(AppBrand.displayName);
    return (
      hd: _plus,
      watermark: '$made · ${AppBrand.siteName}',
      endCard: '$made\n${AppBrand.siteName}',
    );
  }

  RevealVideo _currentVideo(AppL10n l) {
    final key = (_choices, _render(l));
    final current = _video;
    if (current != null && key == _videoKey) return current;
    _videoKey = key;
    final v = _video = _setup.video(key.$1, key.$2);
    _play(v);
    return v;
  }

  void _play(RevealVideo video) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _stage == _Stage.working) return;
      _seconds = video.duration <= 0 ? 1 : video.duration;
      _clock
        ..duration = Duration(milliseconds: (_seconds * 1000).round())
        ..repeat();
    });
  }

  Future<void> _make() async {
    final l = AppL10n.of(context);
    var choices = _choices;
    final locks = VideoRules.locks(choices);
    if (!_plus && locks.isNotEmpty) {
      final answer = await showPlusChoiceSheet(
        context,
        _setup.plan,
        reason: PlusFeature.videoExport,
        headline: _planHeadline(l, locks.first),
        freeLabel: l.videoPlanFree,
      );
      if (!mounted) return;
      switch (answer) {
        case PlusAnswer.closed:
          return;
        case PlusAnswer.free:
          choices = VideoRules.free(choices);
        case PlusAnswer.plus:
      }
    }
    await _export(_setup.video(choices, _render(l)));
  }

  String _planHeadline(AppL10n l, VideoLock lock) => switch (lock) {
    VideoLock.board => switch (_choices.board) {
      VideoBoard.glass => l.videoPlanGlass,
      VideoBoard.greenScreen => l.videoPlanGreen,
      _ => l.videoPlanChalk,
    },
    VideoLock.hand => l.videoPlanHand,
    VideoLock.pages => l.videoPlanPages,
    VideoLock.length => l.videoPlanLength(_lengthLabel(l, _choices.length)),
  };

  Future<void> _setClean(bool clean) async {
    if (!_plus) {
      final l = AppL10n.of(context);
      final bought = await showPlusSheet(
        context,
        _setup.plan,
        reason: PlusFeature.videoExport,
        headline: l.videoPlanClean,
      );
      if (!bought || !mounted) return;
      clean = true;
    }
    setState(() => _clean = clean);
  }

  Future<void> _export(RevealVideo video) async {
    _clock.stop();
    final String path;
    try {
      path = await _setup.outputPath();
    } on Object {
      if (mounted) setState(() => _stage = _Stage.failed);
      return;
    }
    if (!mounted) return;
    final job = VideoExportJob(
      frames: _setup.frames(video),
      encoder: _setup.encoder(),
      path: path,
      seconds: video.duration,
    );
    setState(() {
      _job = job;
      _made = video;
      _stage = _Stage.working;
      _note = null;
    });
    final outcome = await job.run();
    if (!mounted) return;
    setState(() {
      _job = null;
      _path = outcome == VideoExportOutcome.done ? path : null;
      _stage = switch (outcome) {
        VideoExportOutcome.done => _Stage.done,
        VideoExportOutcome.cancelled => _Stage.choosing,
        VideoExportOutcome.failed => _Stage.failed,
      };
    });
    job.dispose();
    _play(_stage == _Stage.done ? video : _currentVideo(AppL10n.of(context)));
  }

  void _choose() {
    setState(() {
      _stage = _Stage.choosing;
      _made = null;
      _note = null;
    });
    final video = _video;
    if (video != null) _play(video);
  }

  Future<void> _deliver() async {
    final path = _path;
    if (path == null) return;
    await _setup.deliver(path);
  }

  Future<void> _saveToPhotos() async {
    final path = _path;
    final save = _setup.saveToPhotos;
    if (path == null || save == null) return;
    final ok = await save(path);
    if (!mounted) return;
    final l = AppL10n.of(context);
    setState(() => _note = ok ? l.videoSavedToPhotos : l.videoPhotosFailed);
  }

  String _lengthLabel(AppL10n l, VideoLength v) => v.seconds < 60
      ? l.videoSeconds(v.seconds)
      : l.videoMinutes(v.seconds ~/ 60);

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final video = _currentVideo(l);
    final choosing = _stage == _Stage.choosing;
    final shown = choosing ? video : _made ?? video;
    final empty = video.isEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.l,
        0,
        BoardSpace.l,
        BoardSpace.l,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: l.videoTitle,
            onClose: () {
              _job?.cancel();
              closeRouteOf(context);
            },
          ),
          _Preview(video: shown, time: _time),
          const SizedBox(height: BoardSpace.m),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...switch (_stage) {
                    _Stage.choosing => _choiceWidgets(l),
                    _Stage.working => _progress(l),
                    _Stage.done => _finished(l),
                    _Stage.failed => _failed(l),
                  },
                  if (_stage != _Stage.working && _note != null) ...[
                    const SizedBox(height: BoardSpace.s),
                    _Caption(_note!, key: const ValueKey('video:note')),
                  ],
                ],
              ),
            ),
          ),
          if (choosing) ...[
            const SizedBox(height: BoardSpace.m),
            BoardButton(
              key: const ValueKey('video:export'),
              label: l.videoMake,
              icon: LucideIcons.clapperboard,
              expand: true,
              onPressed: empty ? null : () => unawaited(_make()),
            ),
          ],
        ],
      ),
    );
  }
}
