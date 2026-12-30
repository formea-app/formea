import AuthenticationServices
import Flutter
import ImageIO
import StoreKit
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    TextRecognitionChannel.register(
      messenger: engineBridge.applicationRegistrar.messenger())
    FrameVideoChannel.register(
      messenger: engineBridge.applicationRegistrar.messenger())
    TouchSamplesRecognizer.connect(
      messenger: engineBridge.applicationRegistrar.messenger())
    PencilActions.connect(
      messenger: engineBridge.applicationRegistrar.messenger())
    ScreenAwakeChannel.register(
      messenger: engineBridge.applicationRegistrar.messenger())
    StoreReviewChannel.register(
      messenger: engineBridge.applicationRegistrar.messenger())
    OpenedFilesChannel.register(
      messenger: engineBridge.applicationRegistrar.messenger())
    WebSignInChannel.register(
      messenger: engineBridge.applicationRegistrar.messenger())
  }
}

enum ScreenAwakeChannel {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterBasicMessageChannel(
      name: "formea/awake", binaryMessenger: messenger,
      codec: FlutterStandardMessageCodec.sharedInstance())
    channel.setMessageHandler { message, reply in
      UIApplication.shared.isIdleTimerDisabled = message as? Bool ?? false
      reply(nil)
    }
  }
}

enum StoreReviewChannel {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "formea/store_review", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "ask" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(nil)
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) else { return }
      if #available(iOS 16.0, *) {
        Task { @MainActor in AppStore.requestReview(in: scene) }
      } else {
        SKStoreReviewController.requestReview(in: scene)
      }
    }
  }
}

enum OpenedFilesChannel {
  private static var channel: FlutterMethodChannel?
  private static var isReady = false
  private static var waiting: [URL] = []

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "formea/opened_files", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "ready" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(nil)
      isReady = true
      let urls = waiting
      waiting = []
      open(urls)
    }
    self.channel = channel
  }

  static func open(_ urls: [URL]) {
    let files = urls.filter { $0.isFileURL }
    guard isReady else {
      waiting += files
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      for url in files {
        let scoped = url.startAccessingSecurityScopedResource()
        let bytes = try? Data(contentsOf: url)
        if scoped { url.stopAccessingSecurityScopedResource() }
        DispatchQueue.main.async { send(url, bytes: bytes) }
      }
    }
  }

  private static func send(_ url: URL, bytes: Data?) {
    var arguments: [String: Any] = ["name": url.lastPathComponent]
    if let bytes = bytes { arguments["bytes"] = FlutterStandardTypedData(bytes: bytes) }
    channel?.invokeMethod("open", arguments: arguments) { answer in
      if answer as? Bool == true, isInInbox(url) { try? FileManager.default.removeItem(at: url) }
    }
  }

  private static func isInInbox(_ url: URL) -> Bool {
    let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    guard let inbox = documents?.appendingPathComponent("Inbox") else { return false }
    return url.deletingLastPathComponent().resolvingSymlinksInPath().path
      == inbox.resolvingSymlinksInPath().path
  }
}

final class WebSignInChannel: NSObject, ASWebAuthenticationPresentationContextProviding {
  private static var shared: WebSignInChannel?
  private var session: ASWebAuthenticationSession?

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "formea/web_sign_in", binaryMessenger: messenger)
    let handler = WebSignInChannel()
    shared = handler
    channel.setMethodCallHandler { call, result in handler.handle(call, result: result) }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "open" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let args = call.arguments as? [String: Any],
      let text = args["url"] as? String, let url = URL(string: text), url.scheme == "https",
      let scheme = args["scheme"] as? String, !scheme.isEmpty
    else {
      result(FlutterError(code: "bad_args", message: "An https url and a scheme are required.", details: nil))
      return
    }
    guard session == nil else {
      result(FlutterError(code: "busy", message: "A sign-in is already open.", details: nil))
      return
    }
    let session = ASWebAuthenticationSession(url: url, callbackURLScheme: scheme) {
      [weak self] callback, error in
      DispatchQueue.main.async {
        self?.session = nil
        if let callback = callback {
          result(callback.absoluteString)
        } else if let error = error as? ASWebAuthenticationSessionError, error.code == .canceledLogin {
          result(nil)
        } else {
          result(FlutterError(code: "failed", message: error?.localizedDescription, details: nil))
        }
      }
    }
    session.presentationContextProvider = self
    self.session = session
    if !session.start() {
      self.session = nil
      result(FlutterError(code: "failed", message: "The sign-in sheet could not open.", details: nil))
    }
  }

  func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
    let windows = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
    return windows.first { $0.isKeyWindow } ?? windows.first ?? ASPresentationAnchor()
  }
}

enum TextRecognitionChannel {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "board/text_recognition", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "recognize" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
        let png = (args["png"] as? FlutterStandardTypedData)?.data
      else {
        result(FlutterError(code: "bad_args", message: "A PNG is required.", details: nil))
        return
      }
      let languages = args["languages"] as? [String] ?? []
      let background = args["background"] as? Bool ?? false
      DispatchQueue.global(qos: background ? .utility : .userInitiated).async {
        let lines = recognize(png: png, languages: languages)
        DispatchQueue.main.async {
          if let lines = lines {
            result(lines)
          } else {
            result(FlutterError(code: "unreadable", message: "The picture could not be read.", details: nil))
          }
        }
      }
    }
  }

  private static func recognize(png: Data, languages: [String]) -> [[String: Any]]? {
    guard let source = CGImageSourceCreateWithData(png as CFData, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { return nil }
    var lines: [[String: Any]] = []
    let request = VNRecognizeTextRequest { request, _ in
      for case let line as VNRecognizedTextObservation in request.results ?? [] {
        guard let best = line.topCandidates(1).first else { continue }
        let box = line.boundingBox
        lines.append([
          "text": best.string,
          "confidence": Double(best.confidence),
          "x": Double(box.minX),
          "y": Double(1 - box.maxY),
          "w": Double(box.width),
          "h": Double(box.height),
        ])
      }
    }
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    if let supported = try? request.supportedRecognitionLanguages() {
      let wanted = languages.compactMap { tag in
        supported.first { $0 == tag } ?? supported.first { $0.hasPrefix(tag.prefix(2) + "-") }
      }
      if !wanted.isEmpty { request.recognitionLanguages = wanted }
    }
    do {
      try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
    } catch {
      return nil
    }
    return lines
  }
}
