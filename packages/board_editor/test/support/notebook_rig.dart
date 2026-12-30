library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'test_rig.dart';

const Vec2 rigSheet = Vec2(400, 600);

TestRig notebookRig({EditorSettings settings = quietSettings}) {
  final rig = TestRig(
    document: notebookDocument(size: rigSheet, ids: SequentialIdGenerator()),
    settings: settings,
  );
  final c = rig.c
    ..run('page.add')
    ..run('page.add')
    ..showPage(const NodeId('n1'))
    ..camera = const Camera(origin: Vec2(-300, 150));
  rig.changes.clear();
  assert(c.pageId == const NodeId('n1'), 'rig starts on the first sheet');
  return rig;
}

const List<NodeId> rigSheets = [NodeId('n1'), NodeId('e1'), NodeId('e3')];

Vec2 screenOf(EditorController c, NodeId sheet, Vec2 p) =>
    c.camera.toScreen(p + c.stripOffsetOf(sheet)!);
