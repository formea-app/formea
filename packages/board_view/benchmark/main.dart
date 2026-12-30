library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'generator.dart';

const String scenario = String.fromEnvironment(
  'SCENARIO',
  defaultValue: 'pan_zoom_1k',
);
const int seconds = int.fromEnvironment('SECONDS', defaultValue: 10);
const int seed = int.fromEnvironment('SEED', defaultValue: 1);

final Stopwatch _sinceStart = Stopwatch()..start();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BoardFonts.load();
  final registry = StandardShapes.registry();
  switch (scenario) {
    case 'pan_zoom_1k':
      _runFrames(_build(registry, 1000), _PanZoom(nodesInView: 1000));
    case 'pan_zoom_10k':
      _runFrames(_build(registry, 10000), _PanZoom(nodesInView: 800));
    case 'drag_200':
      _runFrames(_build(registry, 1000), _Drag(200));
    case 'move_1000':
      _moveTransactions(_build(registry, 2000));
    case 'open_10k':
      _open(registry);
    default:
      _finish({'error': 'unknown SCENARIO "$scenario"'});
  }
}

final class _Bench {
  _Bench(this.board, this.scene, this.measurer)
    : cache = NodePictureCache(scene, context: PaintContext(text: measurer)),
      changes = SceneChanges(scene);

  final BenchBoard board;
  final SceneGeometry scene;
  final FlutterTextMeasurer measurer;
  final NodePictureCache cache;
  final SceneChanges changes;
  final ValueNotifier<ViewTransform> view = ValueNotifier(
    ViewTransform.identity,
  );
}

_Bench _build(ShapeRegistry registry, int total) {
  final board = generateBoard(
    seed: seed,
    counts: BenchCounts.mixed(total),
    registry: registry,
  );
  final measurer = FlutterTextMeasurer();
  final scene = SceneGeometry(
    board.document,
    registry,
    textMeasurer: measurer,
    router: const StandardConnectorRouter(),
  );
  return _Bench(board, scene, measurer);
}

ui.Size _windowSize() {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  return view.physicalSize / view.devicePixelRatio;
}

abstract class _Driver {
  void start(_Bench b);
  void tick(_Bench b, Duration elapsed);
  Map<String, Object?> extra(_Bench b) => const {};
}

final class _PanZoom extends _Driver {
  _PanZoom({required this.nodesInView});

  final int nodesInView;
  late double _zoom;
  late Vec2 _centre;
  final List<int> _visible = [];

  @override
  void start(_Bench b) {
    final size = _windowSize();
    final area = b.board.area;
    final share = math.min(1.0, nodesInView / b.board.document.nodeCount);
    final side = math.sqrt(share);
    _zoom = math.min(
      size.width / (area.width * side),
      size.height / (area.height * side),
    );
    _centre = area.center;
  }

  @override
  void tick(_Bench b, Duration elapsed) {
    final t = elapsed.inMicroseconds / 1e6;
    final size = _windowSize();
    final zoom = _zoom * (1 + 0.2 * math.sin(t * 1.3));
    final radius = 0.1 * b.board.area.width;
    final c = _centre + Vec2(math.cos(t * 0.7), math.sin(t * 0.7)) * radius;
    b.view.value = ViewTransform(
      origin: Vec2(c.x - size.width / zoom / 2, c.y - size.height / zoom / 2),
      zoom: zoom,
    );
    if (_visible.length < 1000) {
      _visible.add(
        b.scene
            .nodesInRect(b.board.page, b.view.value.visibleRect(size))
            .length,
      );
    }
  }

  @override
  Map<String, Object?> extra(_Bench b) => {
    'nodesInView': _visible.isEmpty
        ? 0
        : _visible.reduce((a, c) => a + c) ~/ _visible.length,
  };
}

final class _Drag extends _Driver {
  _Drag(this.count);

  final int count;
  late List<NodeId> _ids;
  late List<Vec2> _from;
  final List<int> _applyMicros = [];

  @override
  void start(_Bench b) {
    final size = _windowSize();
    final area = b.board.area;
    final zoom = math.min(size.width / area.width, size.height / area.height);
    b.view.value = ViewTransform(origin: area.topLeft, zoom: zoom);
    _ids = b.board.shapes.take(count).toList();
    _from = [
      for (final id in _ids)
        switch (b.board.document.node(id)) {
          final ShapeNode n => Vec2(n.x, n.y),
          _ => Vec2.zero,
        },
    ];
  }

  @override
  void tick(_Bench b, Duration elapsed) {
    final t = elapsed.inMicroseconds / 1e6;
    final d = Vec2(60 * math.sin(t * 2), 40 * math.cos(t * 2));
    final sw = Stopwatch()..start();
    b.board.document.apply(
      Transaction(
        [
          for (var i = 0; i < _ids.length; i++)
            UpdateOp(_ids[i], {K.x: _from[i].x + d.x, K.y: _from[i].y + d.y}),
        ],
        label: 'move',
        mergeKey: 'bench-drag',
        interim: true,
      ),
    );
    _applyMicros.add(sw.elapsedMicroseconds);
  }

  @override
  Map<String, Object?> extra(_Bench b) => {
    'dragged': _ids.length,
    'applyMs': _percentiles(_applyMicros),
  };
}

void _runFrames(_Bench b, _Driver driver) {
  final timings = <ui.FrameTiming>[];
  var measuring = false;
  SchedulerBinding.instance.addTimingsCallback((list) {
    if (measuring) timings.addAll(list);
  });
  runApp(_BenchView(bench: b, driver: driver));
  Timer(const Duration(seconds: 1), () => measuring = true);
  Timer(const Duration(seconds: 1 + seconds), () {
    measuring = false;
    _finish({
      'nodes': b.board.document.nodeCount,
      'frames': timings.length,
      'buildMs': _percentiles([
        for (final t in timings) t.buildDuration.inMicroseconds,
      ]),
      'rasterMs': _percentiles([
        for (final t in timings) t.rasterDuration.inMicroseconds,
      ]),
      'totalMs': _percentiles([
        for (final t in timings) t.totalSpan.inMicroseconds,
      ]),
      'over16ms': timings
          .where((t) => t.totalSpan.inMicroseconds > 16667)
          .length,
      'cacheEntries': b.cache.length,
      'recordings': b.cache.recordings,
      ...driver.extra(b),
    });
  });
}

void _moveTransactions(_Bench b) {
  final ids = b.board.shapes.take(1000).toList();
  final apply = <int>[];
  final withScene = <int>[];
  for (var r = 0; r < 100; r++) {
    final ops = [
      for (final id in ids)
        UpdateOp(id, {
          K.x:
              (b.board.document.node(id) as ShapeNode).x +
              (r.isEven ? 5.0 : -5.0),
        }),
    ];
    final sw = Stopwatch()..start();
    b.board.document.apply(Transaction(ops, label: 'move'));
    apply.add(sw.elapsedMicroseconds);
    b.scene.nodesInRect(b.board.page, b.board.area);
    withScene.add(sw.elapsedMicroseconds);
  }
  _finish({
    'moved': ids.length,
    'applyMs': _percentiles(apply),
    'applyAndSceneMs': _percentiles(withScene),
  });
}

void _open(ShapeRegistry registry) {
  final generate = Stopwatch()..start();
  final b = _build(registry, 10000);
  final generated = generate.elapsedMicroseconds;
  final area = b.board.area;
  final size = _windowSize();
  b.view.value = ViewTransform(
    origin: area.topLeft,
    zoom: math.min(size.width / area.width, size.height / area.height),
  );
  runApp(_BenchView(bench: b));
  WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
    _finish({
      'nodes': b.board.document.nodeCount,
      'generateMs': generated / 1000,
      'firstFrameMs': _sinceStart.elapsedMicroseconds / 1000,
    });
  });
}

final class _BenchView extends StatefulWidget {
  const _BenchView({required this.bench, this.driver});

  final _Bench bench;
  final _Driver? driver;

  @override
  State<_BenchView> createState() => _BenchViewState();
}

final class _BenchViewState extends State<_BenchView>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;

  @override
  void initState() {
    super.initState();
    final driver = widget.driver;
    if (driver != null) {
      driver.start(widget.bench);
      _ticker = createTicker((elapsed) => driver.tick(widget.bench, elapsed))
        ..start();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.bench;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: SizedBox.expand(
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: GridPainter(view: b.view, devicePixelRatio: dpr),
              ),
              CustomPaint(
                painter: ScenePainter(
                  scene: b.scene,
                  page: b.board.page,
                  view: b.view,
                  cache: b.cache,
                  changes: b.changes,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Map<String, double> _percentiles(List<int> micros) {
  if (micros.isEmpty) return const {};
  final s = [...micros]..sort();
  double at(double q) =>
      s[math.min(s.length - 1, (q * s.length).floor())] / 1000;
  return {
    'p50': at(0.5),
    'p90': at(0.9),
    'p99': at(0.99),
    'max': s.last / 1000,
  };
}

void _finish(Map<String, Object?> result) {
  final out = {
    'scenario': scenario,
    'seed': seed,
    ...result,
    'rssMb': ProcessInfo.currentRss / (1 << 20),
    'maxRssMb': ProcessInfo.maxRss / (1 << 20),
  };
  // ignore: avoid_print
  print('BENCH_RESULT ${jsonEncode(out)}');
  exit(0);
}
