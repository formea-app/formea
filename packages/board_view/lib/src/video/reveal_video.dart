library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import '../render/asset_images.dart';
import '../render/page_backdrops.dart';
import '../render/text_layout.dart';
import 'hand_painter.dart';
import 'reveal_pen.dart';
import 'reveal_scene.dart';
import 'video_framing.dart';
import 'video_mark.dart';

const double videoEndCardSeconds = 1.2;

const double videoEndCardFade = 0.25;

const double videoMarkBand = 0.05;

final class RevealVideo {
  RevealVideo({
    required this.scene,
    required this.show,
    required this.width,
    required this.height,
    this.board = VideoBoard.whiteboard,
    this.hand = const VideoHandStyle(),
    this.followCamera = true,
    this.watermark,
    this.endCard,
    this.images,
    this.text,
    this.backdrops,
  }) : scenes = List.unmodifiable([
         for (final s in show.scenes)
           RevealScenePainter(
             scene: scene,
             page: s.page,
             plan: s.plan,
             width: width,
             height: height,
             board: board,
             follow: followCamera,
             bottomExtra: watermark == null ? 0 : videoMarkBand,
             leftHanded: hand.leftHanded,
             images: images,
             text: text,
             backdrops: backdrops,
           ),
       ]);

  factory RevealVideo.ofPage({
    required SceneGeometry scene,
    required NodeId page,
    required RevealPlan plan,
    required int width,
    required int height,
    VideoBoard board = VideoBoard.whiteboard,
    VideoHandStyle hand = const VideoHandStyle(),
    bool followCamera = true,
    String? watermark,
    String? endCard,
    AssetImages? images,
    FlutterTextMeasurer? text,
    PageBackdrops? backdrops,
  }) => RevealVideo(
    scene: scene,
    show: RevealShow([RevealScene(page: page, plan: plan, start: 0)]),
    width: width,
    height: height,
    board: board,
    hand: hand,
    followCamera: followCamera,
    watermark: watermark,
    endCard: endCard,
    images: images,
    text: text,
    backdrops: backdrops,
  );

  final SceneGeometry scene;

  final RevealShow show;

  final int width;

  final int height;

  final VideoBoard board;

  final VideoHandStyle hand;

  final bool followCamera;

  final String? watermark;

  final String? endCard;

  final AssetImages? images;

  final FlutterTextMeasurer? text;

  final PageBackdrops? backdrops;

  final List<RevealScenePainter> scenes;

  double get duration =>
      show.duration + (endCard == null ? 0 : videoEndCardSeconds);

  bool get isEmpty => show.isEmpty;

  int frameCount(int fps) => (duration * fps).round();

  RevealPlan get plan => show.scenes.last.plan;

  VideoFraming get framing => scenes.last.framing;

  Future<void> prepare() async {
    for (final s in scenes) {
      await s.prepare();
    }
  }

  void paint(ui.Canvas canvas, double t) {
    final frame = ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    canvas
      ..save()
      ..clipRect(frame);
    final time = math.min(t, show.duration);
    final index = show.sceneIndexAt(time);
    final local = time - show.scenes[index].start;
    scenes[index].paintPage(canvas, local);
    final fade = show.fadeAt(time);
    if (fade > 0 && index + 1 < scenes.length) {
      canvas.saveLayer(
        frame,
        ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, fade),
      );
      scenes[index + 1].paintPage(canvas, 0);
      canvas.restore();
    }
    paintVideoWatermark(canvas, watermark, width: width, height: height);
    final tip = scenes[index].frameTipAt(local);
    if (tip != null) {
      paintVideoHand(
        canvas,
        tip,
        hand,
        size: videoHandSize * math.min(width, height),
        shadow: board != VideoBoard.greenScreen,
      );
    }
    final card = endCard;
    if (card != null && t > show.duration) {
      paintVideoEndCard(
        canvas,
        card,
        width: width,
        height: height,
        board: board,
        opacity: ((t - show.duration) / videoEndCardFade).clamp(0.0, 1.0),
      );
    }
    canvas.restore();
  }

  bool isStill(double a, double b) {
    final lo = math.min(a, b), hi = math.max(a, b);
    final last = show.scenes.last;
    final exit = hand.kind == VideoHandKind.none ? 0.0 : videoHandExit;
    final settled =
        last.start + math.max(last.plan.drawEnd + exit, scenes.last.settledAt);
    if (lo >= settled && hi <= show.duration) return true;
    return endCard != null && lo >= show.duration + videoEndCardFade;
  }

  Vec2? tipAt(double t) {
    final time = math.min(t, show.duration);
    final index = show.sceneIndexAt(time);
    return scenes[index].tipAt(time - show.scenes[index].start);
  }
}
