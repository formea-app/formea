part of 'video_export_sheet.dart';

extension _Choices on _VideoExportSheetState {
  List<Widget> _choiceWidgets(AppL10n l) {
    final c = _choices;
    final hand = c.hand;
    return [
      _Label(l.videoFormat),
      BoardSegmented<VideoFormat>(
        key: const ValueKey('video:format'),
        semanticLabel: l.videoFormat,
        segments: [
          Segment(VideoFormat.vertical, l.videoFormatVertical),
          Segment(VideoFormat.horizontal, l.videoFormatHorizontal),
          Segment(VideoFormat.square, l.videoFormatSquare),
        ],
        selected: c.format,
        onChanged: (f) => _set(c.copyWith(format: f)),
      ),
      const SizedBox(height: BoardSpace.m),
      _Label(l.videoLength),
      _Chips(
        key: const ValueKey('video:length'),
        children: [
          for (final v in VideoLength.values)
            _Chip(
              key: ValueKey('video:length:${v.name}'),
              label: _lengthLabel(l, v),
              selected: c.length == v,
              locked: _locked(VideoRules.lengthNeedsPlus(v)),
              onPressed: () => _set(c.copyWith(length: v)),
            ),
        ],
      ),
      if (_setup.pageCount > 1) ...[
        const SizedBox(height: BoardSpace.m),
        _Label(l.videoPages),
        _Chips(
          key: const ValueKey('video:pages'),
          children: [
            for (final v in VideoPages.values)
              _Chip(
                key: ValueKey('video:pages:${v.name}'),
                label: v == VideoPages.all
                    ? l.videoPagesAll
                    : l.videoPagesCurrent,
                selected: c.pages == v,
                locked: _locked(VideoRules.pagesNeedPlus(v)),
                onPressed: () => _set(c.copyWith(pages: v)),
              ),
          ],
        ),
      ],
      const SizedBox(height: BoardSpace.m),
      _Label(l.videoBoard),
      _Chips(
        key: const ValueKey('video:board'),
        children: [
          for (final v in VideoBoard.values)
            _Chip(
              key: ValueKey('video:board:${v.name}'),
              label: _boardLabel(l, v),
              swatch: Color(v.background?.argb ?? 0xFFFFFFFF),
              selected: c.board == v,
              locked: _locked(VideoRules.boardNeedsPlus(v)),
              onPressed: () => _chooseBoard(v),
            ),
        ],
      ),
      if (c.board == VideoBoard.greenScreen) ...[
        const SizedBox(height: BoardSpace.xs),
        _Caption(l.videoBoardGreenHint, key: const ValueKey('video:green')),
      ],
      const SizedBox(height: BoardSpace.m),
      _Label(l.videoHand),
      BoardSegmented<VideoHandKind>(
        key: const ValueKey('video:hand'),
        semanticLabel: l.videoHand,
        segments: [
          Segment(VideoHandKind.hand, l.videoHandHand),
          Segment(VideoHandKind.tool, l.videoHandPen),
          Segment(VideoHandKind.none, l.videoHandNone),
        ],
        selected: hand.kind,
        onChanged: (k) => _set(c.copyWith(hand: hand.copyWith(kind: k))),
      ),
      if (hand.kind != VideoHandKind.none) ...[
        const SizedBox(height: BoardSpace.s),
        _Chips(
          key: const ValueKey('video:tool'),
          children: [
            for (final v in VideoTool.values)
              _Chip(
                key: ValueKey('video:tool:${v.name}'),
                label: _toolLabel(l, v),
                selected: hand.tool == v,
                locked: _locked(VideoRules.toolNeedsPlus(v)),
                onPressed: () {
                  _toolChosen = true;
                  _set(c.copyWith(hand: hand.copyWith(tool: v)));
                },
              ),
          ],
        ),
      ],
      if (hand.kind == VideoHandKind.hand) ...[
        const SizedBox(height: BoardSpace.s),
        _Chips(
          key: const ValueKey('video:skin'),
          children: [
            for (var i = 0; i < VideoHandStyle.skinCount; i++)
              _Swatch(
                key: ValueKey('video:skin:$i'),
                label: l.videoSkinTone(i + 1),
                color: videoSkinColor(i),
                selected: hand.skin == i,
                onPressed: () => _set(c.copyWith(hand: hand.copyWith(skin: i))),
              ),
          ],
        ),
        const SizedBox(height: BoardSpace.s),
        _Chips(
          key: const ValueKey('video:sleeve'),
          children: [
            for (var i = 0; i < VideoHandStyle.sleeveCount; i++)
              _Swatch(
                key: ValueKey('video:sleeve:$i'),
                label: videoSleeveColor(i) == null
                    ? l.videoSleeveNone
                    : l.videoSleeveColor(i + 1),
                color: videoSleeveColor(i),
                selected: hand.sleeve == i,
                locked: _locked(VideoRules.sleeveNeedsPlus(i)),
                onPressed: () =>
                    _set(c.copyWith(hand: hand.copyWith(sleeve: i))),
              ),
          ],
        ),
        const SizedBox(height: BoardSpace.xs),
        _SwitchRow(
          key: const ValueKey('video:left'),
          label: l.videoLeftHanded,
          value: hand.leftHanded,
          onChanged: (v) =>
              _set(c.copyWith(hand: hand.copyWith(leftHanded: v))),
        ),
      ],
      if (_setup.plan.sells)
        _SwitchRow(
          key: const ValueKey('video:clean'),
          label: l.videoClean,
          value: _plus && _clean,
          locked: !_plus,
          onChanged: (v) => unawaited(_setClean(v)),
        ),
      if (!_plus) ...[
        const SizedBox(height: BoardSpace.s),
        _Caption(
          l.videoFreeNote(
            VideoRules.freeMaxSeconds,
            l.videoWatermark(AppBrand.displayName),
            AppBrand.plusName,
          ),
          key: const ValueKey('video:free'),
        ),
      ],
      if (_video?.isEmpty ?? false) ...[
        const SizedBox(height: BoardSpace.s),
        _Caption(l.videoEmpty, key: const ValueKey('video:empty')),
      ],
    ];
  }

  void _chooseBoard(VideoBoard board) {
    var hand = _choices.hand;
    if (!_toolChosen) {
      final chalk = board == VideoBoard.chalkboard;
      if (chalk && hand.tool == VideoTool.pen) {
        hand = hand.copyWith(tool: VideoTool.chalk);
      } else if (!chalk && hand.tool == VideoTool.chalk) {
        hand = hand.copyWith(tool: VideoTool.pen);
      }
    }
    _set(_choices.copyWith(board: board, hand: hand));
  }

  String _boardLabel(AppL10n l, VideoBoard board) => switch (board) {
    VideoBoard.whiteboard => l.videoBoardWhite,
    VideoBoard.chalkboard => l.videoBoardChalk,
    VideoBoard.glass => l.videoBoardGlass,
    VideoBoard.greenScreen => l.videoBoardGreen,
  };

  String _toolLabel(AppL10n l, VideoTool tool) => switch (tool) {
    VideoTool.pen => l.videoToolPen,
    VideoTool.marker => l.videoToolMarker,
    VideoTool.chalk => l.videoToolChalk,
    VideoTool.pencil => l.videoToolPencil,
  };
}
