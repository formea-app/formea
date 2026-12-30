library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/widgets.dart';

import '../templates/templates.dart';

final Map<BoardProfile, EditorController> _illustrations = {};

EditorController _illustration(BoardProfile p) => _illustrations.putIfAbsent(
  p,
  () => EditorController(
    document: illustrationFor(p),
    shapes: StandardShapes.registry(),
  ),
);

class ProfileIllustration extends StatelessWidget {
  const ProfileIllustration({super.key, required this.profile});

  final BoardProfile profile;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _IllustrationPainter(_illustration(profile)),
    size: Size.infinite,
  );
}

final class _IllustrationPainter extends CustomPainter {
  _IllustrationPainter(this.controller);

  final EditorController controller;

  @override
  void paint(Canvas canvas, Size size) {
    final scene = controller.scene;
    final pages = controller.document.pages;
    if (pages.isEmpty || size.isEmpty) return;
    final page = pages.first.id;
    final ids = scene.nodesInRect(page, scene.boundsOf(page));
    final bounds = scene.boundsOfAll(ids)?.inflate(8);
    if (bounds == null || bounds.isEmpty) return;
    final scale = math.min(
      size.width / bounds.width,
      size.height / bounds.height,
    );
    canvas
      ..save()
      ..translate(
        (size.width - bounds.width * scale) / 2,
        (size.height - bounds.height * scale) / 2,
      )
      ..scale(scale)
      ..translate(-bounds.left, -bounds.top);
    const ctx = PaintContext(shadows: false);
    for (final id in ids) {
      final node = controller.document.node(id);
      if (node == null) continue;
      final toPage = nodeToPage(node, scene);
      if (toPage == null) {
        paintNode(canvas, node, scene, ctx);
      } else {
        canvas
          ..save()
          ..transform(toMatrix4Storage(toPage));
        paintNode(canvas, node, scene, ctx);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IllustrationPainter old) =>
      !identical(old.controller, controller);
}
