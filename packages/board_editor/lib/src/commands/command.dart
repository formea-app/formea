library;

import '../controller.dart';
import '../input.dart';

final class Command {
  const Command({
    required this.id,
    required this.isEnabled,
    required this.run,
    this.isChecked,
  });

  final String id;

  final bool Function(EditorController c) isEnabled;

  final void Function(EditorController c, Object? argument) run;

  final bool Function(EditorController c)? isChecked;
}

final class CommandRegistry {
  final Map<String, Command> _byId = {};

  Command? operator [](String id) => _byId[id];

  Iterable<Command> get all => _byId.values;

  void register(Command c) => _byId[c.id] = c;

  bool unregister(String id) => _byId.remove(id) != null;
}

final class ShortcutBinding {
  const ShortcutBinding(this.commandId, [this.argument]);

  final String commandId;

  final Object? argument;
}

final class ShortcutTable {
  ShortcutTable(Map<String, ShortcutBinding> bindings)
    : _bindings = Map.unmodifiable(bindings);

  final Map<String, ShortcutBinding> _bindings;

  Map<String, ShortcutBinding> get bindings => _bindings;

  static String chordOf(KeyInput e) {
    final m = e.modifiers;
    final b = StringBuffer();
    if (m.primary) b.write('primary+');
    if (m.shift) b.write('shift+');
    if (m.alt) b.write('alt+');
    b.write(e.key.length == 1 ? e.key.toLowerCase() : e.key);
    return b.toString();
  }

  ShortcutBinding? lookup(KeyInput e) => _bindings[chordOf(e)];

  static final ShortcutTable standard = ShortcutTable({
    'primary+z': const ShortcutBinding('edit.undo'),
    'primary+shift+z': const ShortcutBinding('edit.redo'),
    'primary+y': const ShortcutBinding('edit.redo'),
    'primary+x': const ShortcutBinding('edit.cut'),
    'primary+c': const ShortcutBinding('edit.copy'),
    'primary+v': const ShortcutBinding('edit.paste'),
    'primary+d': const ShortcutBinding('edit.duplicate'),
    'primary+a': const ShortcutBinding('edit.selectAll'),
    'Delete': const ShortcutBinding('edit.delete'),
    'Backspace': const ShortcutBinding('edit.delete'),
    'Escape': const ShortcutBinding('edit.deselect'),
    'Enter': const ShortcutBinding('edit.editText'),
    'primary+g': const ShortcutBinding('arrange.group'),
    'primary+shift+g': const ShortcutBinding('arrange.ungroup'),
    'primary+]': const ShortcutBinding('arrange.bringForward'),
    'primary+shift+]': const ShortcutBinding('arrange.bringToFront'),
    'primary+[': const ShortcutBinding('arrange.sendBackward'),
    'primary+shift+[': const ShortcutBinding('arrange.sendToBack'),
    'primary+l': const ShortcutBinding('arrange.lock'),
    'primary+b': const ShortcutBinding('format.bold'),
    'primary+i': const ShortcutBinding('format.italic'),
    'primary+u': const ShortcutBinding('format.underline'),
    'primary+=': const ShortcutBinding('view.zoomIn'),
    'primary+shift+=': const ShortcutBinding('view.zoomIn'),
    'primary+-': const ShortcutBinding('view.zoomOut'),
    'primary+0': const ShortcutBinding('view.actualSize'),
    'primary+1': const ShortcutBinding('view.zoomToFit'),
    'primary+2': const ShortcutBinding('view.zoomToSelection'),
    "primary+'": const ShortcutBinding('view.toggleGrid'),
    "primary+shift+'": const ShortcutBinding('view.toggleSnap'),
    'v': const ShortcutBinding('tool.select'),
    'l': const ShortcutBinding('tool.lasso'),
    'h': const ShortcutBinding('tool.hand'),
    'r': const ShortcutBinding('tool.shape', 'basic.rect'),
    'o': const ShortcutBinding('tool.shape', 'basic.ellipse'),
    's': const ShortcutBinding('tool.shape', 'note.sticky'),
    't': const ShortcutBinding('tool.text'),
    'c': const ShortcutBinding('tool.connector'),
    'w': const ShortcutBinding('tool.wire'),
    'p': const ShortcutBinding('tool.pen'),
    'e': const ShortcutBinding('tool.eraser'),
  });
}
