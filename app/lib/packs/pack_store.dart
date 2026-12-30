library;

import 'dart:async';
import 'dart:convert';

import 'package:board_io/board_io.dart' show StencilRecipeBundle;
import 'package:board_packs/board_packs.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../storage/storage_fs.dart';
import 'my_shapes_store.dart';
import 'pack_compile.dart';
import 'pack_download.dart';

export 'pack_compile.dart' show PackSourceZip;
export 'pack_download.dart' show PackDownloadCancel, PackDownloadProgress;

enum PackImportProblem {
  notThisDownload,

  unreadableZip,

  failed,

  downloadFailed,

  unexpectedDownload,

  cancelled,
}

final class PackImportOutcome {
  const PackImportOutcome.added(StencilPack this.pack, this.icons)
    : problem = null,
      file = null;

  const PackImportOutcome.failed(PackImportProblem this.problem, {this.file})
    : pack = null,
      icons = 0;

  final StencilPack? pack;

  final int icons;

  final PackImportProblem? problem;

  final String? file;

  bool get ok => pack != null;
}

final class PackStore extends ChangeNotifier {
  PackStore({
    required this.fs,
    required this.directory,
    AssetBundle? bundle,
    this.compile = compilePackOffThread,
    this.bundledIds = BoardPackAssets.bundled,
    this.importableIds = BoardPackAssets.importable,
    http.Client Function()? downloadClient,
  }) : _bundle = bundle,
       downloadClient = downloadClient ?? http.Client.new,
       myShapes = MyShapesStore(
         fs: fs,
         directory: p.join(directory, 'custom'),
       ) {
    myShapes.addListener(_onMyShapes);
  }

  final MyShapesStore myShapes;

  final StorageFs fs;

  final String directory;

  final PackCompiler compile;

  final http.Client Function() downloadClient;

  final List<String> bundledIds;

  final List<String> importableIds;

  final AssetBundle? _bundle;
  final Map<String, StencilPack> _packs = {};
  final Set<String> _imported = {};
  final List<WeakReference<MapShapeRegistry>> _registries = [];
  final Map<String, Future<String?>> _recipeTexts = {};
  final Map<String, Future<StencilRecipeBundle?>> _recipes = {};
  Future<void>? _loading;
  bool _disposed = false;

  AssetBundle get _assets => _bundle ?? rootBundle;

  String packPath(String id) => p.join(directory, '$id.boardpack');

  String lockPath(String id) => p.join(directory, '$id.ids.lock');

  List<StencilPack> get packs => [
    for (final id in [...bundledIds, ...importableIds]) ?_packs[id],
  ];

  StencilPack? pack(String id) => _packs[id];

  bool isImported(String id) => _imported.contains(id);

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    for (final id in bundledIds) {
      try {
        final data = await _assets.load(BoardPackAssets.pack(id));
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        final pack = StencilPack.decode(bytes);
        if (pack.id == id) _install(pack, imported: false);
      } on Object catch (e) {
        debugPrint('[packs] bundled pack "$id" not loaded: $e');
      }
    }
    for (final id in importableIds) {
      if (_packs.containsKey(id)) continue;
      try {
        final bytes = await fs.read(packPath(id));
        if (bytes == null) continue;
        final pack = StencilPack.decode(bytes);
        if (pack.id == id) _install(pack, imported: true);
      } on Object catch (e) {
        debugPrint('[packs] saved pack "$id" not loaded: $e');
      }
    }
    await myShapes.load();
  }

  MapShapeRegistry newRegistry() {
    final r = StandardShapes.registry()
      ..addLibrary(myShapes.library, resolver: myShapes.resolve);
    for (final pack in packs) {
      r.addLibrary(pack.library, resolver: pack.resolve);
    }
    _registries.add(WeakReference(r));
    _live();
    return r;
  }

  List<MapShapeRegistry> _live() {
    final out = <MapShapeRegistry>[];
    _registries.removeWhere((ref) {
      final r = ref.target;
      if (r == null) return true;
      out.add(r);
      return false;
    });
    return out;
  }

  void _onMyShapes() {
    if (_disposed) return;
    for (final r in _live()) {
      r.addLibrary(myShapes.library, resolver: myShapes.resolve);
    }
  }

  void _install(StencilPack pack, {required bool imported}) {
    if (_disposed) return;
    _packs[pack.id] = pack;
    if (imported) {
      _imported.add(pack.id);
    } else {
      _imported.remove(pack.id);
    }
    for (final r in _live()) {
      r.addLibrary(pack.library, resolver: pack.resolve);
    }
    notifyListeners();
  }

  void _uninstall(String id) {
    if (_disposed || _packs.remove(id) == null) return;
    _imported.remove(id);
    for (final r in _live()) {
      r.removeLibrary(id);
    }
    notifyListeners();
  }

  Future<String?> _recipeText(String id) =>
      _recipeTexts.putIfAbsent(id, () async {
        if (!importableIds.contains(id)) return null;
        try {
          return await _assets.loadString(
            BoardPackAssets.recipe(id),
            cache: false,
          );
        } on Object catch (e) {
          debugPrint('[packs] recipe "$id" not found: $e');
          return null;
        }
      });

  Future<StencilRecipeBundle?> recipe(String id) =>
      _recipes.putIfAbsent(id, () async {
        final text = await _recipeText(id);
        if (text == null) return null;
        try {
          return StencilRecipeBundle.decode(text);
        } on FormatException catch (e) {
          debugPrint('[packs] recipe "$id" unreadable: $e');
          return null;
        }
      });

  Future<String?> addableName(String id) async =>
      _packs.containsKey(id) || !importableIds.contains(id)
      ? null
      : (await recipe(id))?.recipe.name;

  Future<PackImportOutcome> import(String id, List<PackSourceZip> zips) async {
    await load();
    final text = await _recipeText(id);
    if (text == null || zips.isEmpty) {
      return const PackImportOutcome.failed(PackImportProblem.failed);
    }
    final previous = await _readOrNull(packPath(id));
    final lock = await _readOrNull(lockPath(id));
    final PackCompileResult result;
    try {
      result = await compile(
        PackCompileRequest(
          recipe: text,
          zips: zips,
          lock: lock == null ? null : utf8.decode(lock, allowMalformed: true),
          previous: previous,
        ),
      );
    } on Object catch (e) {
      debugPrint('[packs] build of "$id" failed: $e');
      return const PackImportOutcome.failed(PackImportProblem.failed);
    }
    final unreadable = result.unreadableZip;
    if (unreadable != null) {
      return PackImportOutcome.failed(
        PackImportProblem.unreadableZip,
        file: unreadable,
      );
    }
    final bytes = result.pack;
    final newLock = result.lock;
    if (result.icons == 0 || bytes == null || newLock == null) {
      return const PackImportOutcome.failed(PackImportProblem.notThisDownload);
    }
    final StencilPack pack;
    try {
      pack = StencilPack.decode(bytes);
      await fs.writeAtomic(
        lockPath(id),
        Uint8List.fromList(utf8.encode(newLock)),
      );
      await fs.writeAtomic(packPath(id), bytes);
    } on Object catch (e) {
      debugPrint('[packs] "$id" not saved: $e');
      return const PackImportOutcome.failed(PackImportProblem.failed);
    }
    _install(pack, imported: true);
    return PackImportOutcome.added(pack, result.icons);
  }

  Future<PackImportOutcome> download(
    String id, {
    void Function(PackDownloadProgress progress)? onProgress,
    PackDownloadCancel? cancel,
    VoidCallback? onBuilding,
  }) async {
    final recipe = (await this.recipe(id))?.recipe;
    final urls = [
      for (final u in recipe?.directDownloads ?? const <String>[]) Uri.parse(u),
    ];
    if (urls.isEmpty) {
      return const PackImportOutcome.failed(PackImportProblem.failed);
    }
    final client = downloadClient();
    final PackDownloadResult got;
    try {
      got = await downloadPackZips(
        client,
        urls,
        onProgress: onProgress,
        cancel: cancel,
      );
    } finally {
      client.close();
    }
    switch (got) {
      case PackDownloadCancelled():
        return const PackImportOutcome.failed(PackImportProblem.cancelled);
      case PackDownloadFailed(:final problem, :final url):
        debugPrint('[packs] download of "$id" failed at $url: $problem');
        return PackImportOutcome.failed(switch (problem) {
          PackDownloadProblem.network => PackImportProblem.downloadFailed,
          PackDownloadProblem.unexpected =>
            PackImportProblem.unexpectedDownload,
        });
      case PackDownloaded(:final zips):
        onBuilding?.call();
        final outcome = await import(id, zips);
        return switch (outcome.problem) {
          PackImportProblem.notThisDownload ||
          PackImportProblem.unreadableZip => const PackImportOutcome.failed(
            PackImportProblem.unexpectedDownload,
          ),
          _ => outcome,
        };
    }
  }

  Future<bool> remove(String id) async {
    await load();
    if (!_imported.contains(id)) return false;
    try {
      await fs.delete(packPath(id));
    } on Object catch (e) {
      debugPrint('[packs] "$id" not removed: $e');
      return false;
    }
    _uninstall(id);
    return true;
  }

  Future<Uint8List?> _readOrNull(String path) async {
    try {
      return await fs.read(path);
    } on Object {
      return null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    myShapes
      ..removeListener(_onMyShapes)
      ..dispose();
    super.dispose();
  }
}
