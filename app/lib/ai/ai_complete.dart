library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'ai_client.dart';

ShapeNode? completeTarget(EditorController c) {
  final edited = c.textEdit?.nodeId;
  final ids = edited != null ? [edited] : c.selection.ids;
  if (ids.length != 1) return null;
  final n = c.document.node(ids.single);
  if (n is! ShapeNode || c.document.isLocked(n.id)) return null;
  final text = edited != null ? c.textEdit!.text : n.text;
  return text.plainText.trim().isEmpty ? null : n;
}

String completePrompt(EditorController c, ShapeNode n) {
  final edit = c.textEdit;
  final text =
      (edit != null && edit.nodeId == n.id ? edit.text : n.text).plainText;
  const max = AiClient.maxPromptChars;
  return text.length <= max ? text : text.substring(text.length - max);
}

bool applyComplete(EditorController c, NodeId id, String answer) {
  final add = answer.trim();
  if (add.isEmpty) return false;
  if (c.textEdit != null) c.commitTextEdit();
  final n = c.document.node(id);
  if (n is! ShapeNode) return false;
  final old = n.text;
  final plain = old.plainText;
  final sep = plain.isEmpty || plain.endsWith('\n')
      ? ''
      : add.contains('\n')
      ? '\n'
      : plain.endsWith(' ')
      ? ''
      : ' ';
  final text = RichText([...old.runs, TextRun('$sep$add')]);
  c
    ..select([id])
    ..styleSelection({K.text: text.toJson()}, label: 'Complete with AI');
  return true;
}
