import Flutter
import UIKit
import UIKit.UIGestureRecognizerSubclass

final class TouchSamplesRecognizer: UIGestureRecognizer, UIGestureRecognizerDelegate {
  static func connect(messenger: FlutterBinaryMessenger) {
    channel = FlutterBasicMessageChannel(
      name: "formea/touch_samples", binaryMessenger: messenger,
      codec: FlutterBinaryCodec.sharedInstance())
  }

  private static var channel: FlutterBasicMessageChannel?

  static func attach(to view: UIView) {
    if view.gestureRecognizers?.contains(where: { $0 is TouchSamplesRecognizer }) == true {
      return
    }
    let recognizer = TouchSamplesRecognizer(target: nil, action: nil)
    recognizer.cancelsTouchesInView = false
    recognizer.delaysTouchesBegan = false
    recognizer.delaysTouchesEnded = false
    recognizer.delegate = recognizer
    view.addGestureRecognizer(recognizer)
  }

  override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {}

  override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
    send(touches, event)
  }

  override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
    send(touches, event)
    finishIfLast(event)
  }

  override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
    finishIfLast(event)
  }

  private func finishIfLast(_ event: UIEvent) {
    let active = (event.allTouches ?? []).contains {
      $0.phase != .ended && $0.phase != .cancelled
    }
    if !active { state = .failed }
  }

  func gestureRecognizer(
    _ gestureRecognizer: UIGestureRecognizer,
    shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
  ) -> Bool { true }

  override func canPrevent(_ other: UIGestureRecognizer) -> Bool { false }
  override func canBePrevented(by other: UIGestureRecognizer) -> Bool { false }

  private func send(_ touches: Set<UITouch>, _ event: UIEvent) {
    guard let channel = Self.channel, let view = view else { return }
    var data = Data()
    func int(_ v: Int64) { withUnsafeBytes(of: v) { data.append(contentsOf: $0) } }
    func real(_ v: CGFloat) { withUnsafeBytes(of: Double(v)) { data.append(contentsOf: $0) } }

    for touch in touches where touch.type == .direct || touch.type == .pencil {
      let all = event.coalescedTouches(for: touch) ?? [touch]
      int(Int64(Int(bitPattern: Unmanaged.passUnretained(touch).toOpaque())))
      int(Int64(all.count))
      for t in all {
        let at = t.preciseLocation(in: view)
        let most = t.maximumPossibleForce
        int(Int64(t.timestamp * 1_000_000))
        real(at.x)
        real(at.y)
        real(most > 0 ? t.force / most : 1)
        real(t.altitudeAngle)
        real(t.azimuthAngle(in: nil) - .pi / 2)
      }
    }
    if !data.isEmpty { channel.sendMessage(data) }
  }
}
