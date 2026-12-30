library;

import 'package:board_core/board_core.dart' show VideoBoard;
import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';

enum VideoFormat {
  vertical(1080, 1920),

  horizontal(1920, 1080),

  square(1080, 1080);

  const VideoFormat(this.width, this.height);

  final int width;

  final int height;

  int widthAt({required bool hd}) => hd ? width : width * 2 ~/ 3;

  int heightAt({required bool hd}) => hd ? height : height * 2 ~/ 3;
}

enum VideoLength {
  s15(15),

  s30(30),

  s60(60),

  s180(180);

  const VideoLength(this.seconds);

  final int seconds;
}

enum VideoPages { current, all }

const int videoFps = 30;

@immutable
final class VideoChoices {
  const VideoChoices({
    this.format = VideoFormat.vertical,
    this.length = VideoLength.s15,
    this.board = VideoBoard.whiteboard,
    this.hand = const VideoHandStyle(),
    this.pages = VideoPages.current,
  });

  final VideoFormat format;

  final VideoLength length;

  final VideoBoard board;

  final VideoHandStyle hand;

  final VideoPages pages;

  VideoChoices copyWith({
    VideoFormat? format,
    VideoLength? length,
    VideoBoard? board,
    VideoHandStyle? hand,
    VideoPages? pages,
  }) => VideoChoices(
    format: format ?? this.format,
    length: length ?? this.length,
    board: board ?? this.board,
    hand: hand ?? this.hand,
    pages: pages ?? this.pages,
  );

  @override
  bool operator ==(Object other) =>
      other is VideoChoices &&
      other.format == format &&
      other.length == length &&
      other.board == board &&
      other.hand == hand &&
      other.pages == pages;

  @override
  int get hashCode => Object.hash(format, length, board, hand, pages);
}

enum VideoLock { board, hand, pages, length }

abstract final class VideoRules {
  static const int freeMaxSeconds = 30;

  static bool lengthNeedsPlus(VideoLength length) =>
      length.seconds > freeMaxSeconds;

  static bool boardNeedsPlus(VideoBoard board) =>
      board != VideoBoard.whiteboard;

  static bool toolNeedsPlus(VideoTool tool) => tool != VideoTool.pen;

  static bool sleeveNeedsPlus(int index) =>
      index != VideoHandStyle.defaultSleeve;

  static bool handNeedsPlus(VideoHandStyle hand) => switch (hand.kind) {
    VideoHandKind.none => false,
    VideoHandKind.tool => toolNeedsPlus(hand.tool),
    VideoHandKind.hand =>
      toolNeedsPlus(hand.tool) || sleeveNeedsPlus(hand.sleeve),
  };

  static bool pagesNeedPlus(VideoPages pages) => pages == VideoPages.all;

  static List<VideoLock> locks(VideoChoices choices) => [
    if (boardNeedsPlus(choices.board)) VideoLock.board,
    if (handNeedsPlus(choices.hand)) VideoLock.hand,
    if (pagesNeedPlus(choices.pages)) VideoLock.pages,
    if (lengthNeedsPlus(choices.length)) VideoLock.length,
  ];

  static VideoChoices free(VideoChoices choices) => choices.copyWith(
    length: lengthNeedsPlus(choices.length) ? VideoLength.s30 : null,
    board: VideoBoard.whiteboard,
    hand: choices.hand.copyWith(
      tool: VideoTool.pen,
      sleeve: VideoHandStyle.defaultSleeve,
    ),
    pages: VideoPages.current,
  );
}
