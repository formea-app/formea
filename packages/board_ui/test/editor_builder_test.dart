import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('rebuilds on its bits only', (tester) async {
    final c = makeController();
    var builds = 0;
    await tester.pumpWidget(
      host(
        EditorBuilder(
          controller: c,
          flags: EditorChange.tool,
          builder: (context, c, _) {
            builds++;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(builds, 1);

    c.zoomTo(2);
    await tester.pump();
    expect(builds, 1, reason: 'camera is not a tool change');

    final id = addRect(c);
    await tester.pump();
    c.clearSelection();
    c.select([id]);
    await tester.pump();
    expect(builds, 1, reason: 'document and selection are not tool changes');

    c.setTool('pen');
    await tester.pump();
    expect(builds, 2);
  });

  testWidgets('the child is not rebuilt', (tester) async {
    final c = makeController();
    var childBuilds = 0;
    await tester.pumpWidget(
      host(
        EditorBuilder(
          controller: c,
          flags: EditorChange.selection,
          builder: (context, c, child) => child!,
          child: Builder(
            builder: (_) {
              childBuilds++;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    addRect(c);
    await tester.pump();
    expect(childBuilds, 1);
  });

  testWidgets('stops listening when disposed', (tester) async {
    final c = makeController();
    await tester.pumpWidget(
      host(
        EditorBuilder(
          controller: c,
          flags: EditorChange.tool,
          builder: (context, c, _) => const SizedBox(),
        ),
      ),
    );
    await tester.pumpWidget(host(const SizedBox()));
    c.setTool('pen');
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
