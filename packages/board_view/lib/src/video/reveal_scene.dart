library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import '../render/asset_images.dart';
import '../render/connector_painter.dart';
import '../render/convert.dart';
import '../render/media_painter.dart';
import '../render/page_backdrops.dart';
import '../render/paint_context.dart';
import '../render/paper_paint.dart';
import '../render/rasterizer.dart';
import '../render/shape_painter.dart';
import '../render/stroke_paint.dart';
import '../render/text_layout.dart';
import 'board_paint.dart';
import 'reveal_parts.dart';
import 'reveal_pen.dart';
import 'video_framing.dart';

const double _grainReference = 720;

final class RevealScenePainter {
  RevealScenePainter({
    required this.scene,
    required this.page,
    required this.plan,
    required this.width,
    required this.height,
    this.board = VideoBoard.whiteboard,
    bool follow = true,
    double bottomExtra = 0,
    bool leftHanded = false,
    this.images,
    this.text,
    this.backdrops,
    double margin = 0.06,
  }) {
    final doc = scene.document;
    final p = doc.node(page);
    _sheet = p is PageNode && p.paperRect != null ? p : null;
    _pageColor = (p is PageNode ? p.background : null) ?? ColorValue.white;
    final plain = board == VideoBoard.whiteboard;
    _ctx = PaintContext(
      background: board.isDark
          ? ColorValue.white
          : (board.background ?? _pageColor),
      images: images,
      text: text,
      shadows: plain,
    );
    _bare = _ctx.copyWith(detail: PaintDetail.noText);
    for (var i = 0; i < plan.steps.length; i++) {
      final s = plan.steps[i];
      if (s.target == RevealTarget.node) _stepOf[s.id] = i;
    }
    final query = _sheet?.paperRect ?? scene.boundsOf(page);
    _paintOrder = query.isEmpty
        ? const []
        : [
            for (final id in scene.nodesInRect(page, query))
              if (_stepOf.containsKey(id)) id,
          ];

    final spec = VideoFrameSpec(
      width: width.toDouble(),
      height: height.toDouble(),
      margin: margin,
      bottomExtra: bottomExtra,
    );
    final content =
        revealContentBounds(scene, page, plan) ??
        const Rect2.fromLTWH(0, 0, 1, 1);
    final paper = _sheet?.paperRect;
    final whole = paper == null
        ? spec.viewOf(content)
        : keepViewInside(spec.viewOf(content), paper);
    camera = follow
        ? RevealCamera.follow(
            plan: plan,
            bounds: [
              for (final s in plan.steps)
                s.target == RevealTarget.node ? scene.boundsOf(s.id) : null,
            ],
            frame: spec,
            whole: whole,
          )
        : RevealCamera.still(whole);
    framing = _framingOf(whole);
    final side = math.min(width, height);
    final away = ui.Offset(
      leftHanded ? -0.04 * side : width + 0.04 * side,
      height * 0.78,
    );
    _pen = RevealPen(
      scene: scene,
      plan: plan,
      awayIn: _framingOf(camera.first).toPage(away),
      awayOut: framing.toPage(away),
    );
  }

  final SceneGeometry scene;

  final NodeId page;

  final RevealPlan plan;

  final int width;

  final int height;

  final VideoBoard board;

  final AssetImages? images;

  final FlutterTextMeasurer? text;

  final PageBackdrops? backdrops;

  late final RevealCamera camera;

  late final VideoFraming framing;

  late final PageNode? _sheet;
  late final ColorValue _pageColor;
  late final PaintContext _ctx;
  late final PaintContext _bare;
  final Map<NodeId, int> _stepOf = {};
  late final List<NodeId> _paintOrder;
  late final RevealPen _pen;

  VideoFraming _framingOf(Rect2 view) => VideoFraming.ofView(
    view,
    width: width.toDouble(),
    height: height.toDouble(),
  );

  VideoFraming framingAt(double t) =>
      camera.isMoving ? _framingOf(camera.viewAt(t)) : framing;

  double get settledAt => math.max(plan.drawEnd, camera.settledAt);

  Vec2? tipAt(double t) => _pen.tipAt(t);

  ui.Offset? frameTipAt(double t) {
    final tip = _pen.tipAt(t);
    return tip == null ? null : framingAt(t).toFrame(tip);
  }

  Future<void> prepare() async {
    final doc = scene.document;
    await images?.preload([
      for (final id in _paintOrder)
        if (doc.node(id) case ImageNode(:final asset?)) asset,
    ]);
    final sheet = _sheet;
    final paper = sheet?.paperRect;
    if (sheet != null && paper != null && backdrops != null) {
      if (sheet.paperAsset case final asset?) {
        await backdrops!.load(
          asset,
          sheet.paperAssetPage,
          paper.width * framing.scale,
        );
      }
    }
  }

  void paintPage(ui.Canvas canvas, double t) {
    final frame = ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    final sheet = _sheet;
    final paper = sheet?.paperRect;
    final plain = board == VideoBoard.whiteboard;
    paintVideoBoard(
      canvas,
      board,
      frame,
      whiteboard: sheet == null ? _pageColor : videoDeskColor,
    );
    final f = framingAt(t);
    canvas.save();
    f.apply(canvas);
    final ownPaper =
        sheet != null && (plain || (!board.isDark && sheet.paperAsset != null));
    if (ownPaper) _paintPaper(canvas, sheet, t);
    if (paper != null) canvas.clipRect(toUiRect(paper));
    final layer = videoInkLayerPaint(board);
    if (layer == null) {
      _paintNodes(canvas, f, t);
    } else {
      if (board == VideoBoard.glass) {
        final sigma = 0.011 * math.min(width, height) / f.scale;
        _paintNodes(
          canvas,
          f,
          t,
          layer: ui.Paint()
            ..colorFilter = layer.colorFilter
            ..blendMode = ui.BlendMode.screen
            ..color = const ui.Color(0xB3000000)
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: ui.TileMode.decal,
            ),
          pictures: false,
        );
      }
      _paintNodes(
        canvas,
        f,
        t,
        layer: layer,
        grain: board == VideoBoard.chalkboard,
      );
    }
    canvas.restore();
  }

  void _paintNodes(
    ui.Canvas canvas,
    VideoFraming f,
    double t, {
    ui.Paint? layer,
    bool pictures = true,
    bool grain = false,
  }) {
    var open = false;
    void openLayer() {
      if (layer == null || open) return;
      canvas.saveLayer(null, layer);
      open = true;
    }

    void closeLayer() {
      if (!open) return;
      if (grain) {
        canvas.drawRect(
          toUiRect(f.visibleRect.inflate(2 / f.scale)),
          ChalkGrain.paint(
            pixel: math.min(width, height) / _grainReference / framing.scale,
            origin: ui.Offset.zero,
          ),
        );
      }
      canvas.restore();
      open = false;
    }

    final sheet = _sheet;
    if (layer != null && sheet != null) {
      openLayer();
      _paintPaper(canvas, sheet, t);
    }
    final doc = scene.document;
    bool drawn(NodeId id) {
      final index = _stepOf[id];
      return index != null && t >= plan.steps[index].end;
    }

    for (final id in _paintOrder) {
      final index = _stepOf[id]!;
      final step = plan.steps[index];
      if (t < step.start) continue;
      final node = doc.node(id);
      if (node == null) continue;
      if (layer != null) {
        if (node is ImageNode) {
          closeLayer();
          if (!pictures) continue;
        } else {
          openLayer();
        }
      }
      if (t >= step.end) {
        paintOffShared(
          canvas,
          (scene.sharedRuns(page)[node.id] ?? const []).where(
            (r) => drawn(r.under),
          ),
          () => paintNodeOnPage(canvas, node, scene, _ctx),
        );
      } else {
        _paintPart(canvas, index, step, node, t);
      }
    }

    final struck = scene.struckLabels(page).where((l) => l.showsWith(drawn));
    final joints = scene.wireJoints(page).where((j) => j.showsWith(drawn));
    if (struck.isNotEmpty || joints.isNotEmpty) {
      openLayer();
      paintStruckLabels(canvas, struck, scene, _ctx);
      paintWireJoints(canvas, joints);
    }
    closeLayer();
  }

  void _paintPart(
    ui.Canvas canvas,
    int index,
    RevealStep step,
    Node node,
    double t,
  ) {
    final phase = step.phaseAt(t)!;
    final p = phase.progressAt(t);
    final g = _pen.geometryOf(index);
    if (phase.kind == RevealPhaseKind.travel) return;
    if (phase.kind == RevealPhaseKind.fade) {
      _faded(canvas, p, () => paintNodeOnPage(canvas, node, scene, _ctx));
      return;
    }
    switch (node) {
      case InkNode():
        canvas
          ..save()
          ..transform(toMatrix4Storage(node.toPage));
        paintInk(canvas, node, samples: g.samples!.start(p));
        canvas.restore();
      case ShapeNode():
        _paintShapePart(canvas, step, node, phase.kind, p, g);
      case ConnectorNode():
        final line = g.path!;
        if (phase.kind == RevealPhaseKind.trace) {
          drawStroke(
            canvas,
            line.start(p),
            node.stroke,
            opacity: node.opacity,
            roundJoins: true,
            roundCaps: true,
          );
        } else {
          drawStroke(
            canvas,
            line.path,
            node.stroke,
            opacity: node.opacity,
            roundJoins: true,
            roundCaps: true,
          );
          _faded(canvas, p, () => paintNodeOnPage(canvas, node, scene, _ctx));
        }
      default:
        _faded(canvas, p, () => paintNodeOnPage(canvas, node, scene, _ctx));
    }
  }

  void _paintShapePart(
    ui.Canvas canvas,
    RevealStep step,
    ShapeNode node,
    RevealPhaseKind kind,
    double p,
    StepGeometry g,
  ) {
    final traced = step.phaseOf(RevealPhaseKind.trace) != null;
    void outline(double share) {
      if (!traced) return;
      final lineArt =
          scene.shapeGeometry(node).outlinePaint == OutlinePaint.strokeOnly;
      canvas
        ..save()
        ..transform(toMatrix4Storage(node.toPage));
      drawStroke(
        canvas,
        g.path!.start(share),
        node.stroke,
        opacity: node.opacity,
        roundJoins: lineArt,
        roundCaps: lineArt,
      );
      canvas.restore();
    }

    switch (kind) {
      case RevealPhaseKind.trace:
        outline(p);
      case RevealPhaseKind.body:
        outline(1);
        _faded(canvas, p, () => paintNodeOnPage(canvas, node, scene, _bare));
      case RevealPhaseKind.text:
        final sweep = g.sweep;
        if (sweep == null) {
          paintNodeOnPage(canvas, node, scene, _ctx);
          return;
        }
        paintNodeOnPage(canvas, node, scene, _bare);
        final text = step.phaseOf(RevealPhaseKind.text)!;
        final clip = sweep.clip(textWritten(p, textGlideOf(text)));
        canvas
          ..save()
          ..transform(toMatrix4Storage(node.toPage));
        if (clip != null) {
          final layout = sweep.layout;
          canvas.clipPath(
            layout.isPlainFrame
                ? clip
                : clip.transform(toMatrix4Storage(layout.frame)),
          );
        }
        paintShapeText(canvas, node, scene, _ctx);
        canvas.restore();
      case RevealPhaseKind.travel || RevealPhaseKind.fade:
        break;
    }
  }

  void _faded(ui.Canvas canvas, double alpha, void Function() paint) {
    if (alpha <= 0) return;
    if (alpha >= 1) {
      paint();
      return;
    }
    canvas.saveLayer(
      null,
      ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, alpha),
    );
    paint();
    canvas.restore();
  }

  void _paintPaper(ui.Canvas canvas, PageNode sheet, double t) {
    final widthPx = sheet.paperRect!.width * framing.scale;
    final backdrop =
        plan.steps.isNotEmpty &&
            plan.steps.first.target == RevealTarget.backdrop
        ? plan.steps.first
        : null;
    if (backdrop == null || t >= backdrop.end) {
      paintSheetPaper(canvas, sheet, widthPx: widthPx, backdrops: backdrops);
      return;
    }
    paintSheetPaper(canvas, sheet, widthPx: widthPx);
    final fade = backdrop.phaseOf(RevealPhaseKind.fade);
    final p = fade == null ? 0.0 : fade.progressAt(t);
    _faded(
      canvas,
      p,
      () => paintSheetPaper(
        canvas,
        sheet,
        widthPx: widthPx,
        backdrops: backdrops,
      ),
    );
  }
}
