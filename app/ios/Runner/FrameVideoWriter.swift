import AVFoundation
import Accelerate
import Foundation

#if os(iOS)
  import Flutter
  import Photos
#else
  import FlutterMacOS
#endif

enum FrameVideoChannel {
  private static var writer: FrameVideoWriter?

  private static let queue = DispatchQueue(label: "board.video_encoder", qos: .userInitiated)

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "board/video_encoder", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      #if os(iOS)
        if call.method == "saveToPhotos" {
          saveToPhotos(path: args["path"] as? String, result: result)
          return
        }
      #endif
      queue.async {
        let answer = handle(method: call.method, args: args)
        DispatchQueue.main.async { result(answer) }
      }
    }
  }

  private static func handle(method: String, args: [String: Any]) -> Any? {
    do {
      switch method {
      case "start":
        guard let path = args["path"] as? String,
          let width = args["width"] as? Int,
          let height = args["height"] as? Int,
          let fps = args["fps"] as? Int,
          let bitRate = args["bitRate"] as? Int
        else { return FlutterError(code: "bad_args", message: "start needs path, size, fps and bit rate.", details: nil) }
        writer?.cancel()
        writer = nil
        writer = try FrameVideoWriter(
          url: URL(fileURLWithPath: path), width: width, height: height, fps: fps, bitRate: bitRate)
        return nil
      case "frame":
        guard let rgba = (args["rgba"] as? FlutterStandardTypedData)?.data else {
          return FlutterError(code: "bad_args", message: "frame needs RGBA bytes.", details: nil)
        }
        try current().append(rgba: rgba)
        return nil
      case "repeat":
        try current().repeatLast()
        return nil
      case "finish":
        let w = try current()
        writer = nil
        try w.finish()
        return nil
      case "cancel":
        writer?.cancel()
        writer = nil
        return nil
      default:
        return FlutterMethodNotImplemented
      }
    } catch {
      writer?.cancel()
      writer = nil
      return FlutterError(code: "encode_failed", message: error.localizedDescription, details: nil)
    }
  }

  private static func current() throws -> FrameVideoWriter {
    guard let w = writer else { throw FrameVideoError.notStarted }
    return w
  }

  #if os(iOS)
    private static func saveToPhotos(path: String?, result: @escaping FlutterResult) {
      guard let path = path else {
        result(false)
        return
      }
      let url = URL(fileURLWithPath: path)
      PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
        guard status == .authorized || status == .limited else {
          DispatchQueue.main.async { result(false) }
          return
        }
        PHPhotoLibrary.shared().performChanges({
          _ = PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
        }) { ok, _ in
          DispatchQueue.main.async { result(ok) }
        }
      }
    }
  #endif
}

enum FrameVideoError: LocalizedError {
  case notStarted
  case wrongFrameSize(expected: Int, got: Int)
  case noPixelBuffer
  case stalled
  case writer(String)

  var errorDescription: String? {
    switch self {
    case .notStarted: return "No video is being written."
    case let .wrongFrameSize(expected, got): return "A frame must have \(expected) bytes, not \(got)."
    case .noPixelBuffer: return "No pixel buffer is available."
    case .stalled: return "The encoder stopped taking frames."
    case let .writer(message): return message
    }
  }
}

final class FrameVideoWriter {
  private let url: URL
  private let width: Int
  private let height: Int
  private let fps: Int32
  private let writer: AVAssetWriter
  private let input: AVAssetWriterInput
  private let adaptor: AVAssetWriterInputPixelBufferAdaptor
  private var frames: Int64 = 0
  private var last: CVPixelBuffer?

  init(url: URL, width: Int, height: Int, fps: Int, bitRate: Int) throws {
    self.url = url
    self.width = width
    self.height = height
    self.fps = Int32(fps)
    let files = FileManager.default
    try files.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    if files.fileExists(atPath: url.path) { try files.removeItem(at: url) }

    writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
    writer.shouldOptimizeForNetworkUse = true
    input = AVAssetWriterInput(
      mediaType: .video,
      outputSettings: [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: width,
        AVVideoHeightKey: height,
        AVVideoCompressionPropertiesKey: [
          AVVideoAverageBitRateKey: bitRate,
          AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
          AVVideoMaxKeyFrameIntervalKey: fps * 2,
          AVVideoExpectedSourceFrameRateKey: fps,
        ],
      ])
    input.expectsMediaDataInRealTime = false
    adaptor = AVAssetWriterInputPixelBufferAdaptor(
      assetWriterInput: input,
      sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferWidthKey as String: width,
        kCVPixelBufferHeightKey as String: height,
      ])
    guard writer.canAdd(input) else { throw FrameVideoError.writer("The video settings are not supported.") }
    writer.add(input)
    guard writer.startWriting() else {
      throw FrameVideoError.writer(writer.error?.localizedDescription ?? "The file could not be started.")
    }
    writer.startSession(atSourceTime: .zero)
  }

  func append(rgba: Data) throws {
    let expected = width * height * 4
    guard rgba.count == expected else { throw FrameVideoError.wrongFrameSize(expected: expected, got: rgba.count) }
    guard let pool = adaptor.pixelBufferPool else { throw failure() }
    var made: CVPixelBuffer?
    guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &made) == kCVReturnSuccess, let buffer = made else {
      throw FrameVideoError.noPixelBuffer
    }
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    guard let base = CVPixelBufferGetBaseAddress(buffer) else { throw FrameVideoError.noPixelBuffer }
    let status: vImage_Error = rgba.withUnsafeBytes { raw in
      var source = vImage_Buffer(
        data: UnsafeMutableRawPointer(mutating: raw.baseAddress!),
        height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: width * 4)
      var target = vImage_Buffer(
        data: base, height: vImagePixelCount(height), width: vImagePixelCount(width),
        rowBytes: CVPixelBufferGetBytesPerRow(buffer))
      let order: [UInt8] = [2, 1, 0, 3]
      return vImagePermuteChannels_ARGB8888(&source, &target, order, vImage_Flags(kvImageNoFlags))
    }
    guard status == kvImageNoError else { throw FrameVideoError.writer("The frame could not be converted (\(status)).") }
    try push(buffer)
    last = buffer
  }

  func repeatLast() throws {
    guard let buffer = last else { throw FrameVideoError.notStarted }
    try push(buffer)
  }

  func finish() throws {
    input.markAsFinished()
    let done = DispatchSemaphore(value: 0)
    writer.finishWriting { done.signal() }
    done.wait()
    last = nil
    guard writer.status == .completed else {
      try? FileManager.default.removeItem(at: url)
      throw failure()
    }
  }

  func cancel() {
    if writer.status == .writing { writer.cancelWriting() }
    last = nil
    try? FileManager.default.removeItem(at: url)
  }

  private func push(_ buffer: CVPixelBuffer) throws {
    var waited = 0
    while !input.isReadyForMoreMediaData {
      guard writer.status == .writing else { throw failure() }
      guard waited < 5000 else { throw FrameVideoError.stalled }
      Thread.sleep(forTimeInterval: 0.002)
      waited += 1
    }
    let time = CMTime(value: frames, timescale: fps)
    guard adaptor.append(buffer, withPresentationTime: time) else { throw failure() }
    frames += 1
  }

  private func failure() -> FrameVideoError {
    .writer(writer.error?.localizedDescription ?? "The video could not be written.")
  }
}
