library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../ai/ai_client.dart';
import '../audio/audio_deck.dart';
import '../audio/sound_device.dart';
import '../audio/sound_platform.dart';
import '../cloud/cloud_account.dart';
import '../cloud/cloud_config.dart';
import '../cloud/platform_credential_store.dart';
import '../packs/pack_compile.dart';
import '../packs/pack_download.dart' show offlineHttpClient;
import '../packs/pack_store.dart';
import '../pdf/pdf_engine.dart';
import '../plan/dodo_bridge.dart';
import '../plan/plan_account.dart';
import '../plan/plan_store.dart';
import '../plan/purchase_bridge.dart';
import '../plan/revenuecat_bridge.dart';
import '../plan/revenuecat_client.dart';
import '../plan/store_choice.dart';
import '../platform/app_links.dart';
import '../platform/file_dialogs.dart';
import '../platform/image_normalizer.dart';
import '../platform/native_bridges.dart';
import '../platform/outside_drop_region.dart';
import '../platform/store_review.dart';
import '../platform/system_clipboard.dart';
import '../platform/touch_dialogs.dart';
import '../platform/url_opener.dart';
import '../recognition/page_text_sheet.dart' show readingLanguages;
import '../recognition/text_recognizer.dart';
import '../search/handwriting_index.dart';
import '../search/handwriting_reader.dart';
import '../search/library_search.dart';
import '../session/clock.dart';
import '../session/renderer.dart';
import '../session/session_env.dart';
import '../shell/shortcuts.dart';
import '../storage/library_store.dart';
import '../storage/platform_storage.dart';
import '../storage/settings_store.dart';
import '../storage/storage_fs.dart';
import '../sync/cloud_sync.dart';
import '../sync/sync_links.dart';
import '../video/video_export.dart' show VideoServices, platformVideoServices;
import '../welcome/welcome_gate.dart';

final class AppServices {
  AppServices({
    required this.env,
    required this.fs,
    required this.library,
    required this.settings,
    required this.dialogs,
    required this.packs,
    this.dropBridge = const NoDropBridge(),
    this.links = const NoUrlOpener(),
    PlanStore? plan,
    SoundDevice sound = const NoSoundDevice(),
    this.recognizer = const NoTextRecognizer(),
    this.cloud,
    this.sync,
    WelcomeGate? welcome,
    this.video,
    this.appLinks,
    this.review,
    PlanAccountLink? purchases,
    WordsReader? readWords,
    this.handwriting,
  }) : plan = plan ?? PlanStore.memory(),
       welcome = welcome ?? WelcomeGate(),
       audio = AudioDeck(device: sound, clock: env.clock),
       search = LibrarySearch(
         library: library,
         engine: env.pdfEngine,
         handwriting: handwriting,
         read: readWords,
       ) {
    this.purchases = purchases ?? PlanAccountLink(this.plan, cloud);
    this.plan
      ..includesAi = cloud != null
      ..includesCloud = sync != null
      ..includesVideo = video != null;
  }

  final SessionEnv env;

  final StorageFs fs;

  final LibraryStore library;

  final LibrarySearch search;

  final HandwritingIndex? handwriting;

  final SettingsStore settings;

  final FileDialogs dialogs;

  final DropBridge dropBridge;

  final PackStore packs;

  final UrlOpener links;

  final PlanStore plan;

  late final PlanAccountLink purchases;

  final AudioDeck audio;

  final TextRecognizer recognizer;

  final CloudAccount? cloud;

  final CloudSync? sync;

  final WelcomeGate welcome;

  final VideoServices? video;

  final Stream<Uri>? appLinks;

  final StoreReview? review;

  AiClient? get ai => switch (cloud) {
    final CloudAccount a => AiClient(a),
    null => null,
  };

  static Future<AppServices> platform({bool welcome = false}) async {
    final disk = platformStorageFs();
    final StorageFs fs = disk ?? MemoryStorageFs();
    final String dir;
    if (kIsWeb || disk == null) {
      dir = '/app';
    } else {
      dir = (await getApplicationSupportDirectory()).path;
    }
    final packs = PackStore(fs: fs, directory: p.join(dir, 'packs'));
    unawaited(packs.load());
    final config = CloudConfig.fromEnvironment();
    final cloud = config == null
        ? null
        : CloudAccount(
            config: config,
            store: platformCredentialStore(),
            headerSession: kIsWeb,
            makesDeviceAccounts: !kIsWeb,
          );
    final library = await LibraryStore.open(fs, p.join(dir, 'library'));
    final plan = await PlanStore.open(
      fs,
      p.join(dir, 'plan.json'),
      _platformStore(cloud),
    );
    final purchases = PlanAccountLink(plan, cloud);
    if (cloud != null) {
      unawaited(cloud.restore().whenComplete(purchases.start));
    } else {
      purchases.start();
    }
    const clock = SystemClock();
    final sync = cloud == null
        ? null
        : CloudSync(
            account: cloud,
            library: library,
            links: await SyncLinks.open(fs, p.join(dir, 'cloud')),
            clock: clock,
            plan: plan,
          );
    sync?.start();
    final settings = await SettingsStore.open(fs, p.join(dir, 'settings.json'));
    final recognizer = platformTextRecognizer();
    final reader = HandwritingReader(
      recognizer: recognizer,
      clock: clock,
      languages: () => _readingLanguages(settings),
    );
    return AppServices(
      env: SessionEnv(
        clock: clock,
        clipboard: kIsWeb ? TextClipboard() : NativeClipboard.create(),
        normalizer: const CodecImageNormalizer(),
        renderer: FlutterDocumentRenderer(),
        shapes: packs.newRegistry,
        customShapes: packs.myShapes,
        shortcuts: appShortcutTable,
        handwriting: reader,
      ),
      fs: fs,
      library: library,
      settings: settings,
      dialogs: _platformDialogs(kIsWeb ? null : disk),
      packs: packs,
      dropBridge: const NativeDropBridge(),
      links: platformUrlOpener(),
      sound: platformSoundDevice(),
      recognizer: recognizer,
      handwriting: HandwritingIndex(
        library: library,
        reader: reader,
        take: takeInkOffThread,
      )..start(),
      cloud: cloud,
      sync: sync,
      plan: plan,
      welcome: WelcomeGate(enabled: welcome),
      video: platformVideoServices(),
      appLinks: cloud == null ? null : platformAppLinks(),
      review: platformStoreReview(),
      purchases: purchases,
      readWords: readWordsOffThread,
    );
  }

  static List<String> _readingLanguages(SettingsStore settings) =>
      readingLanguages(
        settings.value.languageCode ??
            PlatformDispatcher.instance.locale.toLanguageTag(),
      );

  static PurchaseBridge _platformStore(CloudAccount? cloud) {
    const preview = bool.fromEnvironment('PLUS_PREVIEW');
    return choosePurchaseBridge(
      web: kIsWeb,
      platform: defaultTargetPlatform,
      cloud: cloud,
      dodo: const bool.fromEnvironment('FORMEA_DODO'),
      dodoBridge: (account) {
        final bridge = DodoBridge(
          account: account,
          store: CloudDodoStore(account),
          links: platformUrlOpener(),
        );
        Timer(const Duration(seconds: 1), () => unawaited(bridge.warmOffers()));
        return bridge;
      },
      revenueCat: (key) =>
          RevenueCatBridge(client: const PurchasesRcClient(), apiKey: key),
      appleKey: const String.fromEnvironment('FORMEA_RC_APPLE_KEY'),
      googleKey: const String.fromEnvironment('FORMEA_RC_GOOGLE_KEY'),
      preview: preview || kDebugMode,
    );
  }

  static FileDialogs _platformDialogs(StorageFs? disk) {
    final files = FileSelectorDialogs(disk);
    final touch =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android);
    if (!touch || disk == null) return files;
    return TouchFileDialogs(fs: disk, files: files);
  }

  static Future<AppServices> memory({
    required AppClock clock,
    required DocumentRenderer renderer,
    required FileDialogs dialogs,
    SystemClipboard? clipboard,
    ImageNormalizer normalizer = const CodecImageNormalizer(),
    MemoryStorageFs? fs,
    DropBridge dropBridge = const NoDropBridge(),
    UrlOpener links = const NoUrlOpener(),
    PlanStore? plan,
    SoundDevice sound = const NoSoundDevice(),
    TextRecognizer recognizer = const NoTextRecognizer(),
    InkPicture inkPicture = drawInk,
    CloudAccount? cloud,
    bool cloudCopy = false,
    bool welcome = false,
    AssetBundle? packAssets,
    PackCompiler compilePacks = compilePackOffThread,
    http.Client Function()? packDownloads,
    VideoServices? video,
    Stream<Uri>? appLinks,
    StoreReview? review,
    PdfEngine? pdfEngine,
  }) async {
    final store = fs ?? MemoryStorageFs();
    final library = await LibraryStore.open(
      store,
      '/support/library',
      now: clock.now,
    );
    final sync = cloud == null || !cloudCopy
        ? null
        : CloudSync(
            account: cloud,
            library: library,
            links: await SyncLinks.open(store, '/support/cloud'),
            clock: clock,
            plan: plan,
          );
    sync?.start();
    final packs = PackStore(
      fs: store,
      directory: '/support/packs',
      bundle: packAssets,
      compile: compilePacks,
      downloadClient: packDownloads ?? offlineHttpClient,
    );
    final reader = HandwritingReader(
      recognizer: recognizer,
      clock: clock,
      picture: inkPicture,
    );
    return AppServices(
      env: SessionEnv(
        clock: clock,
        clipboard: clipboard ?? MemoryClipboard(),
        normalizer: normalizer,
        renderer: renderer,
        shapes: packs.newRegistry,
        customShapes: packs.myShapes,
        shortcuts: appShortcutTable,
        pdfEngine: pdfEngine,
        handwriting: reader,
      ),
      fs: store,
      library: library,
      settings: await SettingsStore.open(store, '/support/settings.json'),
      dialogs: dialogs,
      packs: packs,
      dropBridge: dropBridge,
      links: links,
      plan: plan,
      sound: sound,
      recognizer: recognizer,
      handwriting: HandwritingIndex(library: library, reader: reader),
      cloud: cloud,
      sync: sync,
      welcome: WelcomeGate(enabled: welcome),
      video: video,
      appLinks: appLinks,
      review: review,
    );
  }
}
