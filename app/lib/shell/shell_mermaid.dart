part of 'shell_controller.dart';

void _showInserted(EditorController c, List<NodeId> ids) {
  final b = c.scene.boundsOfAll(ids);
  final v = c.visibleRect;
  if (b != null &&
      (b.left < v.left ||
          b.top < v.top ||
          b.right > v.right ||
          b.bottom > v.bottom)) {
    c.run('view.zoomToSelection');
  }
}

extension MermaidActions on ShellController {
  bool canInsertMermaid(DocumentSession s) =>
      s.controller.profile.id != BoardProfile.notebook;

  Future<void> insertMermaid(DocumentSession s) async {
    if (!canInsertMermaid(s)) return;
    final diagram = await askMermaid?.call();
    if (diagram == null || s.isClosed) return;
    final c = s.controller;
    _showInserted(c, drawMermaid(c, diagram).ids);
  }
}
