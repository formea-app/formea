library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

const String pasteHereCommand = 'edit.pasteHere';

const String zoomTo50Command = 'view.zoomTo50';

const String zoomTo200Command = 'view.zoomTo200';

void ensureTouchCommands(EditorController controller) {
  final r = controller.commands;
  void add(Command command) {
    if (r[command.id] == null) r.register(command);
  }

  bool always(EditorController _) => true;
  add(
    Command(
      id: pasteHereCommand,
      isEnabled: (c) => c.canRun('edit.paste'),
      run: (c, arg) {
        final payload = c.copiedPayload;
        if (arg is Vec2 && payload != null && !payload.isEmpty) {
          c.paste(payload, at: arg);
        } else {
          c.run('edit.paste');
        }
      },
    ),
  );
  Command zoom(String id, double level) => Command(
    id: id,
    isEnabled: always,
    run: (c, _) => c.zoomTo(level),
    isChecked: (c) => (c.camera.zoom - level).abs() < 1e-9,
  );
  add(zoom(zoomTo50Command, 0.5));
  add(zoom(zoomTo200Command, 2));
}
