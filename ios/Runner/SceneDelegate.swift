import Flutter
import UIKit
import WidgetKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
    super.scene(scene, willConnectTo: session, options: options)
    SystemInbox.receive(options.urlContexts)
  }

  override func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: contexts)
    SystemInbox.receive(contexts)
  }
}

/// What iOS hands the app from outside: a tap on a widget, or a reply left by
/// the share sheet. Also passes the day on to the widgets.
enum SystemInbox {
  private static var channel: FlutterMethodChannel?
  private static var link: String?

  static func receive(_ contexts: Set<UIOpenURLContext>) {
    guard let host = contexts.first(where: { $0.url.scheme == "forkcast" })?.url.host else { return }
    link = host
    channel?.invokeMethod("arrived", arguments: nil)
  }

  static func connect(_ messenger: FlutterBinaryMessenger) {
    let c = FlutterMethodChannel(name: "forkcast/system", binaryMessenger: messenger)
    channel = c
    c.setMethodCallHandler { call, result in
      switch call.method {
      case "take":
        // Each delivery is handed over once.
        let store = DaySnapshot.store
        let shared = store?.string(forKey: DaySnapshot.sharedText)
        store?.removeObject(forKey: DaySnapshot.sharedText)
        result(["link": link, "shared": shared])
        link = nil
      case "publish":
        if let json = call.arguments as? String, DaySnapshot.store?.string(forKey: DaySnapshot.key) != json {
          DaySnapshot.store?.set(json, forKey: DaySnapshot.key)
          WidgetCenter.shared.reloadAllTimelines()
        }
        result(nil)
      case "clear":
        DaySnapshot.store?.removeObject(forKey: DaySnapshot.key)
        DaySnapshot.store?.removeObject(forKey: DaySnapshot.sharedText)
        WidgetCenter.shared.reloadAllTimelines()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
