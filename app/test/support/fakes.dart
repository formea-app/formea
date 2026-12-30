import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/audio/sound_device.dart';
import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/packs/pack_compile.dart';
import 'package:board_app/pdf/pdf_engine.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/platform/store_review.dart';
import 'package:board_app/platform/system_clipboard.dart';
import 'package:board_app/platform/url_opener.dart';
import 'package:board_app/recognition/text_recognizer.dart';
import 'package:board_app/search/handwriting_reader.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/storage/document_source.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_app/video/video_export.dart' show VideoServices;
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_view/board_view.dart';
import 'package:http/http.dart' as http;

import 'repo_assets.dart';

final Uint8List tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

final class FakeRenderer implements DocumentRenderer {
  FakeRenderer({this.draw});

  final Future<Uint8List?> Function(EditorController c)? draw;

  int previews = 0;

  @override
  Future<Uint8List?> preview(EditorController c, AssetImages images) async {
    previews++;
    return draw == null ? tinyPng : await draw!(c);
  }

  @override
  Future<Uint8List?> selectionPng(
    EditorController c,
    List<NodeId> ids,
    AssetImages images,
  ) async => tinyPng;

  @override
  Future<Uint8List?> pagePng(
    EditorController c,
    AssetImages images, {
    PageBackdrops? backdrops,
  }) async => tinyPng;

  @override
  Future<Uint8List?> contentPng(EditorController c, AssetImages images) async =>
      tinyPng;

  @override
  Future<Uint8List> pageSvg(
    EditorController c,
    Map<String, AssetBlob> assets, {
    Map<BackdropRef, Uint8List> backdrops = const {},
    bool carry = false,
  }) async => Uint8List.fromList(
    utf8.encode(
      SvgExporter.export(
        c.scene,
        c.pageId,
        assets: assets,
        backdrops: backdrops,
        carry: carry,
      ),
    ),
  );

  @override
  Future<Uint8List> documentPdf(
    EditorController c,
    Map<String, AssetBlob> assets,
  ) async => Uint8List.fromList(utf8.encode('%PDF-1.7'));
}

final class FakeDialogs implements FileDialogs, SvgDialogs {
  PickedFile? document;

  PickedFile? drawio;

  List<PickedFile> drawios = const [];

  List<PickedFile> images = const [];

  List<PickedFile> zips = const [];

  List<PickedFile> svgs = const [];

  int svgAsks = 0;

  String? saveLocation;

  final List<(String, Uint8List, FileKind)> exports = [];

  bool declineSave = false;

  @override
  bool canChooseSaveLocation = true;

  @override
  Future<PickedFile?> openDocument() async => document;

  @override
  Future<List<PickedFile>> openDrawios() async => [?drawio, ...drawios];

  @override
  Future<List<PickedFile>> openImages() async => images;

  @override
  Future<List<PickedFile>> openZips() async => zips;

  @override
  Future<List<PickedFile>> openSvgs() async {
    svgAsks++;
    return svgs;
  }

  @override
  Future<String?> chooseSaveLocation(String suggestedName) async =>
      saveLocation;

  @override
  Future<bool> saveExport(
    String suggestedName,
    Uint8List bytes,
    FileKind kind,
  ) async {
    if (declineSave) return false;
    exports.add((suggestedName, bytes, kind));
    return true;
  }

  @override
  void localize(String Function(FileKind kind) describe) {}
}

final class FlakySource implements DocumentSource {
  Uint8List? bytes;

  Object? failing;

  int writes = 0;

  @override
  String get key => 'memory:flaky';

  @override
  bool get isLibrary => false;

  @override
  bool get wantsPreview => false;

  @override
  String? get fileName => 'flaky.board';

  @override
  Future<Uint8List> read() async => bytes!;

  @override
  Future<void> write(Uint8List bytes, SaveInfo info) async {
    final f = failing;
    if (f != null) throw f;
    this.bytes = bytes;
    writes++;
  }
}

Future<PackCompileResult> compileInPlace(PackCompileRequest request) async =>
    compilePack(request);

final class FakeUrlOpener implements UrlOpener {
  final List<Uri> opened = [];

  bool succeeds = true;

  @override
  bool get canOpen => true;

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return succeeds;
  }
}

final class FakeTextRecognizer implements TextRecognizer {
  List<RecognizedLine>? lines = const [];

  final List<List<String>> asked = [];

  @override
  bool isAvailable = true;

  @override
  Future<List<RecognizedLine>?> recognize(
    Uint8List png, {
    List<String> languages = const [],
    bool background = false,
  }) async {
    asked.add(languages);
    return lines;
  }
}

final class FakeSoundDevice implements SoundDevice {
  RecordStart startAnswer = RecordStart.started;

  Uint8List? nextSound = Uint8List.fromList(const [1, 2, 3, 4, 5]);

  final List<String> calls = [];

  bool recording = false;

  final StreamController<int> _position = StreamController<int>.broadcast(
    sync: true,
  );
  final StreamController<void> _completed = StreamController<void>.broadcast(
    sync: true,
  );

  @override
  bool canRecord = true;

  void reportPosition(int ms) => _position.add(ms);

  void reportCompleted() => _completed.add(null);

  @override
  Future<RecordStart> startRecording() async {
    calls.add('record');
    if (startAnswer == RecordStart.started) recording = true;
    return startAnswer;
  }

  @override
  Future<RecordedSound?> stopRecording() async {
    calls.add('stop');
    recording = false;
    final bytes = nextSound;
    return bytes == null
        ? null
        : RecordedSound(bytes: bytes, mime: 'audio/mp4');
  }

  @override
  Future<void> play(String id, Uint8List bytes, String mime) async =>
      calls.add('play:$id');

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> resume() async => calls.add('resume');

  @override
  Future<void> seek(int ms) async => calls.add('seek:$ms');

  @override
  Future<void> stopPlayback() async => calls.add('stopPlayback');

  @override
  Stream<int> get positionMs => _position.stream;

  @override
  Stream<void> get completed => _completed.stream;

  @override
  Future<void> dispose() async {
    await _position.close();
    await _completed.close();
  }
}

Future<AppServices> memoryServices({
  ManualClock? clock,
  FileDialogs? dialogs,
  MemoryClipboard? clipboard,
  MemoryStorageFs? fs,
  UrlOpener links = const NoUrlOpener(),
  PlanStore? plan,
  SoundDevice sound = const NoSoundDevice(),
  TextRecognizer recognizer = const NoTextRecognizer(),
  InkPicture inkPicture = drawInk,
  CloudAccount? cloud,
  bool cloudCopy = false,
  bool welcome = false,
  VideoServices? video,
  http.Client Function()? packDownloads,
  Stream<Uri>? appLinks,
  StoreReview? review,
  PdfEngine? pdfEngine,
  Future<Uint8List?> Function(EditorController c)? preview,
}) => AppServices.memory(
  clock: clock ?? ManualClock(),
  renderer: FakeRenderer(draw: preview),
  dialogs: dialogs ?? FakeDialogs(),
  clipboard: clipboard ?? MemoryClipboard(),
  fs: fs,
  links: links,
  plan: plan,
  sound: sound,
  recognizer: recognizer,
  inkPicture: inkPicture,
  cloud: cloud,
  cloudCopy: cloudCopy,
  welcome: welcome,
  packAssets: RepoAssetBundle(),
  compilePacks: compileInPlace,
  packDownloads: packDownloads,
  video: video,
  appLinks: appLinks,
  review: review,
  pdfEngine: pdfEngine,
);

String documentJson(Document doc) {
  Object? canonical(Object? v) => switch (v) {
    final Map<String, Object?> m => {
      for (final k in m.keys.toList()..sort()) k: canonical(m[k]),
    },
    final List<Object?> l => [for (final e in l) canonical(e)],
    _ => v,
  };
  final nodes = [for (final n in doc.toNodeList()) canonical(n.toJson())]
    ..sort((a, b) => '${(a! as Map)['id']}'.compareTo('${(b! as Map)['id']}'));
  return jsonEncode(nodes);
}
