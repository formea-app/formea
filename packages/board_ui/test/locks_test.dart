import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_ui/src/notebook/notebook_pickers.dart';
import 'package:board_ui/src/notebook/notebook_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/harness.dart';

Widget _papers(List<String> picked) => Builder(
  builder: (context) => CustomScrollView(
    slivers: paperTemplateSlivers(
      l: BoardL10n.of(context),
      width: 595,
      height: 842,
      color: PaperColors.white.color,
      selected: null,
      onPick: picked.add,
    ),
  ),
);

Finder _lockOn(String id) => find.descendant(
  of: find.byKey(ValueKey('notebook:paper:$id')),
  matching: find.byIcon(LucideIcons.lock),
);

void main() {
  testWidgets('without a host no paper is locked', (tester) async {
    final picked = <String>[];
    await tester.pumpWidget(host(_papers(picked)));
    expect(find.byIcon(LucideIcons.lock), findsNothing);
    await tester.tap(find.byKey(const ValueKey('notebook:paper:dots')));
    expect(picked, ['dots']);
  });

  testWidgets('a locked paper wears a lock and asks the host first', (
    tester,
  ) async {
    final picked = <String>[];
    final asked = <(BoardLockKind, String)>[];
    var answer = false;
    var unlocked = false;
    var revision = 0;
    late StateSetter rebuild;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return BoardLocks(
              isLocked: (kind, id) => !unlocked && id == 'dots',
              unlock: (context, kind, id) async {
                asked.add((kind, id));
                return answer;
              },
              revision: revision,
              child: _papers(picked),
            );
          },
        ),
      ),
    );
    expect(_lockOn('dots'), findsOneWidget);
    expect(_lockOn('blank'), findsNothing);
    expect(
      tester
          .widget<NotebookTile>(
            find.byKey(const ValueKey('notebook:paper:dots')),
          )
          .locked,
      isTrue,
    );

    await tester.tap(find.byKey(const ValueKey('notebook:paper:blank')));
    expect(picked, ['blank']);
    expect(asked, isEmpty);

    await tester.tap(find.byKey(const ValueKey('notebook:paper:dots')));
    await tester.pump();
    expect(asked, [(BoardLockKind.paper, 'dots')]);
    expect(picked, ['blank']);

    answer = true;
    await tester.tap(find.byKey(const ValueKey('notebook:paper:dots')));
    await tester.pump();
    expect(picked, ['blank', 'dots']);

    rebuild(() {
      unlocked = true;
      revision++;
    });
    await tester.pump();
    expect(_lockOn('dots'), findsNothing);
  });
}
