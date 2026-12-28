import AVFoundation
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let sounds = SoundPlayer()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Let flutter_local_notifications present reminders while the app is open.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ForkcastSound") else { return }
    let channel = FlutterMethodChannel(name: "forkcast/sound", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [sounds] call, result in
      if call.method == "play", let a = call.arguments as? [String: Any], let name = a["name"] as? String {
        sounds.play(name, volume: (a["volume"] as? Double) ?? 1)
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    if let paste = engineBridge.pluginRegistry.registrar(forPlugin: "ForkcastPaste") {
      FlutterMethodChannel(name: "forkcast/paste", binaryMessenger: paste.messenger())
        .setMethodCallHandler { _, result in
          if #available(iOS 16.0, *) { result(true) } else { result(false) }
        }
      SystemInbox.connect(paste.messenger())
      paste.register(PasteButtonFactory(messenger: paste.messenger()), withId: "forkcast/paste")
    }
  }
}

/// Apple's paste control: one tap, no "Allow Paste?" question.
final class PasteButtonFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) { self.messenger = messenger }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }

  func create(withFrame frame: CGRect, viewIdentifier id: Int64, arguments args: Any?) -> FlutterPlatformView {
    let colors = args as? [String: Any]
    return PasteButtonView(
      frame: frame,
      channel: FlutterMethodChannel(name: "forkcast/paste/\(id)", binaryMessenger: messenger),
      background: UIColor(argb: colors?["background"]),
      foreground: UIColor(argb: colors?["foreground"]))
  }
}

final class PasteButtonView: NSObject, FlutterPlatformView {
  private let host: PasteHost

  init(frame: CGRect, channel: FlutterMethodChannel, background: UIColor, foreground: UIColor) {
    host = PasteHost(frame: frame)
    super.init()
    host.onText = { channel.invokeMethod("pasted", arguments: $0) }
    guard #available(iOS 16.0, *) else { return }
    let look = UIPasteControl.Configuration()
    look.baseBackgroundColor = background
    look.baseForegroundColor = foreground
    look.cornerStyle = .capsule
    look.displayMode = .iconAndLabel
    let control = UIPasteControl(configuration: look)
    control.target = host
    control.frame = host.bounds
    control.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    host.addSubview(control)
  }

  func view() -> UIView { host }
}

/// Receives the pasted text from the control.
final class PasteHost: UIView {
  var onText: ((String) -> Void)?

  override init(frame: CGRect) {
    super.init(frame: frame)
    pasteConfiguration = UIPasteConfiguration(forAccepting: NSString.self)
  }

  required init?(coder: NSCoder) { nil }

  override func paste(itemProviders: [NSItemProvider]) {
    guard let item = itemProviders.first(where: { $0.canLoadObject(ofClass: NSString.self) }) else { return }
    item.loadObject(ofClass: NSString.self) { [weak self] text, _ in
      DispatchQueue.main.async { self?.onText?((text as? String) ?? "") }
    }
  }
}

extension UIColor {
  /// A color sent from Dart as a 32-bit ARGB number.
  convenience init(argb: Any?) {
    let v = (argb as? NSNumber)?.uint32Value ?? 0xFF00_0000
    self.init(
      red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255,
      alpha: CGFloat(v >> 24) / 255)
  }
}

/// Plays the app's short sounds. The ambient session obeys the Silent switch
/// and mixes with whatever music is on.
final class SoundPlayer {
  private let queue = DispatchQueue(label: "forkcast.sound", qos: .userInteractive)
  private var players: [String: [AVAudioPlayer]] = [:]
  private var ready = false

  func play(_ name: String, volume: Double) {
    queue.async { [self] in
      if !ready {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        ready = true
      }
      guard let player = idle(name) else { return }
      player.volume = Float(min(1, max(0, volume)))
      player.currentTime = 0
      player.play()
    }
  }

  /// A player that is free, so quick repeats overlap instead of cutting off.
  private func idle(_ name: String) -> AVAudioPlayer? {
    let pool = players[name] ?? []
    if let free = pool.first(where: { !$0.isPlaying }) { return free }
    if pool.count >= 3 { return pool.first }
    guard let url = Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Sounds"),
      let player = try? AVAudioPlayer(contentsOf: url)
    else { return nil }
    player.prepareToPlay()
    players[name] = pool + [player]
    return player
  }
}
