import Cocoa
import FlutterMacOS
import app_links

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  override func application(
    _ application: NSApplication, continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([any NSUserActivityRestoring]) -> Void
  ) -> Bool {
    guard let url = AppLinks.shared.getUniversalLink(userActivity) else { return false }
    AppLinks.shared.handleLink(link: url.absoluteString)
    return true
  }

  override func application(_ application: NSApplication, open urls: [URL]) {
    OpenedFilesChannel.open(urls.filter { $0.isFileURL })
    let links = urls.filter { !$0.isFileURL }
    if !links.isEmpty { super.application(application, open: links) }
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
    guard isReady else {
      waiting += urls
      return
    }
    for url in urls {
      channel?.invokeMethod("open", arguments: ["name": url.lastPathComponent, "path": url.path])
    }
  }
}
