import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart' hide RichText;
import 'package:board_core/board_core.dart' as core show RichText;
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../support/harness.dart' show host;
import 'notebook_rig.dart' show scrollAndTap;

final String? _dir = Platform.environment['BOARD_PREVIEW_DIR'];

const Size _phone = Size(390, 844);
const EdgeInsets _phoneSafeArea = EdgeInsets.only(top: 47, bottom: 34);
const Size _tablet = Size(1024, 768);

final String _green = CoverDesigns.palette[2].toHex();

Future<void> _loadFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json'))
          as List<Object?>;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final family = entry['family']! as String;
    if (family.contains('lucide') && !family.endsWith('/Lucide')) continue;
    final loader = FontLoader(family);
    for (final font
        in (entry['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

Map<String, Object?> _text(String s) => {
  K.text: core.RichText.plain(s).toJson(),
};

EditorController _notebook() {
  final c = EditorController(
    document: notebookDocument(
      title: 'Biology',
      paper: 'ruled.wide',
      cover: 'plain',
      ids: SequentialIdGenerator(),
    ),
    shapes: StandardShapes.registry(),
    textMeasurer: FlutterTextMeasurer(),
    ids: SequentialIdGenerator(prefix: 'e'),
    settings: const EditorSettings(),
  );
  const notes = [
    ('Cells and tissues', 'ruled.wide'),
    ('Photosynthesis', 'grid.small'),
    ('The water cycle', 'dots'),
    ('Questions for Friday', 'ruled.wide'),
  ];
  for (var i = 0; i < notes.length; i++) {
    final (title, paper) = notes[i];
    if (c.strip == null || i > 0) c.run('page.add', {K.paper: paper});
    c.insertShape(
      'basic.text',
      center: const Vec2(300, 90),
      w: 460,
      props: _text(title),
    );
    c.insertShape(
      'note.sticky',
      center: Vec2(180 + 40.0 * i, 300),
      props: _text('Read chapter ${i + 3}'),
    );
    c.insertShape('basic.rect', center: Vec2(400, 520 + 30.0 * i));
  }
  c.select(const []);
  c.run('page.goTo', 1);
  return c;
}

Future<void> _shoot(
  WidgetTester tester, {
  required String name,
  required Size size,
  required Widget Function(EditorController c) app,
  required Future<void> Function(WidgetTester tester) open,
  EdgeInsets safeArea = EdgeInsets.zero,
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  int settleRounds = 8,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(
      left: safeArea.left,
      top: safeArea.top,
      right: safeArea.right,
      bottom: safeArea.bottom,
    );
  addTearDown(tester.view.reset);
  final hardShadows = debugDisableShadows;
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = hardShadows);
  await tester.runAsync(_loadFonts);
  final c = _notebook();
  final boundary = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: host(app(c), locale: locale, brightness: brightness),
    ),
  );
  await tester.pump();
  c.run('view.fitWidth');
  await tester.pump(const Duration(milliseconds: 400));
  await open(tester);
  for (var i = 0; i < settleRounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
  await tester.pumpWidget(const SizedBox());
  c.dispose();
  debugDisableShadows = hardShadows;
}

Widget _library(EditorController _) => BoardDensityScope(
  initial: BoardDensity.touch,
  child: SafeArea(
    child: Align(
      alignment: Alignment.topLeft,
      child: Builder(
        builder: (context) => TextButton(
          key: const ValueKey('open'),
          onPressed: () => showNewNotebookSheet(
            context,
            initial: const NotebookSetup(title: 'Biology, second term'),
          ),
          child: const Text('New notebook'),
        ),
      ),
    ),
  ),
);

Widget _workspace(EditorController c) => BoardWorkspace(
  controller: c,
  canvas: BoardView(controller: c, theme: BoardTheme.canvas),
  initialDensity: BoardDensity.touch,
  leading: const Padding(
    padding: EdgeInsets.symmetric(horizontal: 8),
    child: Icon(LucideIcons.chevronLeft, size: 20),
  ),
  title: const Text('Biology, second term'),
);

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

void main() {
  final skip = _dir == null;

  testWidgets('new notebook, phone, cover', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'new_notebook_phone_cover',
      size: _phone,
      safeArea: _phoneSafeArea,
      app: _library,
      open: (tester) async {
        await _tap(tester, 'open');
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.tap(find.text('Cover'));
        await tester.pumpAndSettle();
        await scrollAndTap(
          tester,
          find.byKey(const ValueKey('notebook:cover:ribbon')),
        );
        await scrollAndTap(
          tester,
          find.byKey(ValueKey('notebook:coverColor:$_green')),
        );
      },
    );
  });

  testWidgets('new notebook, phone, paper', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'new_notebook_phone_paper',
      size: _phone,
      safeArea: _phoneSafeArea,
      locale: const Locale('es'),
      app: _library,
      open: (tester) async {
        await _tap(tester, 'open');
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.tap(find.text('Papel'));
        await tester.pumpAndSettle();
      },
    );
  });

  testWidgets('new notebook, tablet', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'new_notebook_tablet',
      size: _tablet,
      app: _library,
      open: (tester) async {
        await _tap(tester, 'open');
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
      },
    );
  });

  testWidgets('page scrubber, phone', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'page_scrubber_phone',
      size: _phone,
      safeArea: _phoneSafeArea,
      app: _workspace,
      open: (tester) async {},
    );
  });

  testWidgets('page scrubber while dragged, phone', skip: skip, (tester) async {
    TestGesture? held;
    await _shoot(
      tester,
      name: 'page_scrubber_dragging_phone',
      size: _phone,
      safeArea: _phoneSafeArea,
      app: _workspace,
      open: (tester) async {
        final track = tester.getRect(
          find.byKey(const ValueKey('pageScrubber')),
        );
        final g = await tester.startGesture(
          Offset(track.center.dx, track.top + 40),
        );
        for (var i = 1; i <= 10; i++) {
          await g.moveTo(
            Offset(track.center.dx, track.top + 40 + track.height * 0.06 * i),
          );
          await tester.pump(const Duration(milliseconds: 16));
        }
        held = g;
      },
    );
    await held?.up();
  });

  for (final (name, wait) in const [
    ('page_added_gliding_phone', 160),
    ('page_added_phone', 700),
  ]) {
    testWidgets(name, skip: skip, (tester) async {
      await _shoot(
        tester,
        name: name,
        size: _phone,
        safeArea: _phoneSafeArea,
        app: (c) => BoardNoticeHost(child: _workspace(c)),
        settleRounds: 0,
        open: (tester) async {
          await _tap(tester, 'topbar:menu');
          await _tap(tester, 'menu:addPage');
          await tester.tap(find.byKey(const ValueKey('addPage:like')));
          for (var t = 0; t < wait; t += 20) {
            await tester.pump(const Duration(milliseconds: 20));
          }
        },
      );
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  }

  testWidgets('add page, phone', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'add_page_phone',
      size: _phone,
      safeArea: _phoneSafeArea,
      app: _workspace,
      open: (tester) async {
        await _tap(tester, 'topbar:menu');
        await _tap(tester, 'menu:addPage');
      },
    );
  });

  testWidgets('page navigator, phone', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'page_navigator_phone',
      size: _phone,
      safeArea: _phoneSafeArea,
      app: _workspace,
      open: (tester) => _tap(tester, 'pagePill'),
    );
  });

  testWidgets('page navigator, tablet', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'page_navigator_tablet',
      size: _tablet,
      locale: const Locale('es'),
      brightness: Brightness.dark,
      app: _workspace,
      open: (tester) => _tap(tester, 'topbar:pages'),
    );
  });

  testWidgets('clear page, phone', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'clear_page_phone',
      size: _phone,
      safeArea: _phoneSafeArea,
      locale: const Locale('es'),
      app: (c) => BoardNoticeHost(child: _workspace(c)),
      open: (tester) => _tap(tester, 'dock:tool.eraser'),
    );
  });

  testWidgets('page cleared, phone', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'page_cleared_phone',
      size: _phone,
      safeArea: _phoneSafeArea,
      locale: const Locale('es'),
      app: (c) => BoardNoticeHost(child: _workspace(c)),
      open: (tester) async {
        await _tap(tester, 'dock:tool.eraser');
        await tester.tap(find.byKey(const ValueKey('eraser:clearPage')));
        await tester.pump(const Duration(milliseconds: 600));
      },
    );
  });

  testWidgets('clear page warning, tablet', skip: skip, (tester) async {
    await _shoot(
      tester,
      name: 'clear_page_warning_tablet',
      size: _tablet,
      locale: const Locale('es'),
      app: (c) => BoardNoticeHost(child: _workspace(c)),
      open: (tester) async {
        await _tap(tester, 'topbar:menu');
        await _tap(tester, 'menu:clearPage');
      },
    );
  });
}
