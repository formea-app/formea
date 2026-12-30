import Flutter
import UIKit

final class PencilActions: NSObject, UIPencilInteractionDelegate {
  private static let shared = PencilActions()
  private var channel: FlutterBasicMessageChannel?

  static func connect(messenger: FlutterBinaryMessenger) {
    shared.channel = FlutterBasicMessageChannel(
      name: "formea/pencil", binaryMessenger: messenger,
      codec: FlutterStringCodec.sharedInstance())
  }

  static func attach(to view: UIView) {
    if view.interactions.contains(where: { $0 is UIPencilInteraction }) { return }
    let interaction = UIPencilInteraction()
    interaction.delegate = shared
    view.addInteraction(interaction)
  }

  func pencilInteractionDidTap(_ interaction: UIPencilInteraction) {
    send(UIPencilInteraction.preferredTapAction)
  }

  @available(iOS 17.5, *)
  func pencilInteraction(
    _ interaction: UIPencilInteraction, didReceiveTap tap: UIPencilInteraction.Tap
  ) {
    send(UIPencilInteraction.preferredTapAction)
  }

  @available(iOS 17.5, *)
  func pencilInteraction(
    _ interaction: UIPencilInteraction,
    didReceiveSqueeze squeeze: UIPencilInteraction.Squeeze
  ) {
    guard squeeze.phase == .ended else { return }
    send(UIPencilInteraction.preferredSqueezeAction)
  }

  private func send(_ action: UIPencilPreferredAction) {
    guard let name = Self.name(of: action) else { return }
    channel?.sendMessage(name)
  }

  private static func name(of action: UIPencilPreferredAction) -> String? {
    if #available(iOS 17.5, *), action == .showContextualPalette {
      return "showContextualPalette"
    }
    if #available(iOS 16.0, *), action == .showInkAttributes {
      return "showInkAttributes"
    }
    switch action {
    case .switchEraser: return "switchEraser"
    case .switchPrevious: return "switchPrevious"
    case .showColorPalette: return "showColorPalette"
    default: return nil
    }
  }
}
