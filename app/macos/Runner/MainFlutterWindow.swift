import AuthenticationServices
import Cocoa
import FlutterMacOS
import ImageIO
import StoreKit
import Vision

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.contentMinSize = NSSize(width: 360, height: 480)

    RegisterGeneratedPlugins(registry: flutterViewController)
    TextRecognitionChannel.register(
      messenger: flutterViewController.engine.binaryMessenger)
    FrameVideoChannel.register(
      messenger: flutterViewController.engine.binaryMessenger)
    OpenedFilesChannel.register(
      messenger: flutterViewController.engine.binaryMessenger)
    ScreenAwakeChannel.register(
      messenger: flutterViewController.engine.binaryMessenger)
    StoreReviewChannel.register(
      messenger: flutterViewController.engine.binaryMessenger)
    WebSignInChannel.register(
      messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

enum ScreenAwakeChannel {
  private static var activity: NSObjectProtocol?

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterBasicMessageChannel(
      name: "formea/awake", binaryMessenger: messenger,
      codec: FlutterStandardMessageCodec.sharedInstance())
    channel.setMessageHandler { message, reply in
      if let held = activity {
        ProcessInfo.processInfo.endActivity(held)
        activity = nil
      }
      if message as? Bool ?? false {
        activity = ProcessInfo.processInfo.beginActivity(
          options: [.userInitiated, .idleDisplaySleepDisabled],
          reason: "Presenting a document")
      }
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
      guard let page = NSApp.mainWindow?.contentViewController else { return }
      if #available(macOS 13.0, *) {
        Task { @MainActor in AppStore.requestReview(in: page) }
      } else {
        SKStoreReviewController.requestReview()
      }
    }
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
    return NSApplication.shared.keyWindow ?? NSApplication.shared.windows.first ?? ASPresentationAnchor()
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
