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
