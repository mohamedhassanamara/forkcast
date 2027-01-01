import AVFoundation
import Flutter
import UIKit
import UserNotifications
import Vision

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
    if let label = engineBridge.pluginRegistry.registrar(forPlugin: "ForkcastLabel") {
      FlutterMethodChannel(name: "forkcast/label", binaryMessenger: label.messenger())
        .setMethodCallHandler { call, result in
          guard call.method == "read", let a = call.arguments as? [String: Any], let photo = a["photo"] as? FlutterStandardTypedData else {
            return result(FlutterMethodNotImplemented)
          }
          DispatchQueue.global(qos: .userInitiated).async {
            let words = Result { try LabelText.words(in: photo.data, arabic: a["arabic"] as? Bool ?? false) }
            DispatchQueue.main.async {
              switch words {
              case .success(let w): result(w)
              case .failure(let e): result(FlutterError(code: "unreadable", message: e.localizedDescription, details: nil))
              }
            }
          }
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

/// Reads the words on a photographed label with Apple's text recognizer, which
/// works on the phone, without internet.
enum LabelText {
  private static let whole = CGRect(x: 0, y: 0, width: 1, height: 1)

  /// Each word as `[text, left x, left y, right x, right y, height]`, in pixels from the top left.
  static func words(in photo: Data, arabic: Bool) throws -> [[Any]] {
    guard let image = UIImage(data: photo), let cg = image.cgImage else { throw CocoaError(.fileReadCorruptFile) }
    let handler = VNImageRequestHandler(cgImage: cg, orientation: CGImagePropertyOrientation(image.imageOrientation))
    var area = whole
    var found = try look(handler, area, arabic)
    // A second look at the table alone finds the short values the first one skips.
    let text = found.map(\.boundingBox).reduce(CGRect.null) { $0.union($1) }
    if !text.isNull {
      let table = CGRect(x: text.minX - 0.03, y: text.minY - 0.08, width: text.width + 0.06, height: text.height + 0.11).intersection(whole)
      let closer = try look(handler, table, arabic)
      if closer.count >= found.count { (found, area) = (closer, table) }
    }

    // UIImage.size is upright, like the positions.
    let (w, h) = (image.size.width * image.scale, image.size.height * image.scale)
    func pixel(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
      CGPoint(x: (area.minX + (a.x + b.x) / 2 * area.width) * w, y: (1 - area.minY - (a.y + b.y) / 2 * area.height) * h)
    }
    var words: [[Any]] = []
    for line in found {
      guard let text = line.topCandidates(1).first else { continue }
      for word in text.string.split(separator: " ") {
        let box: VNRectangleObservation = ((try? text.boundingBox(for: word.startIndex..<word.endIndex)) ?? nil) ?? line
        let left = pixel(box.topLeft, box.bottomLeft)
        let right = pixel(box.topRight, box.bottomRight)
        let height = hypot((box.topLeft.x - box.bottomLeft.x) * area.width * w, (box.topLeft.y - box.bottomLeft.y) * area.height * h)
        words.append([String(word), Double(left.x), Double(left.y), Double(right.x), Double(right.y), Double(height)])
      }
    }
    return words
  }

  private static func look(_ handler: VNImageRequestHandler, _ area: CGRect, _ arabic: Bool) throws -> [VNRecognizedTextObservation] {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    // Correction is for prose; it can change numbers.
    request.usesLanguageCorrection = false
    let known = try request.supportedRecognitionLanguages()
    request.recognitionLanguages = ((arabic ? ["ar-SA"] : []) + ["fr-FR", "en-US"]).filter(known.contains)
    request.regionOfInterest = area
    try handler.perform([request])
    return request.results ?? []
  }
}

extension CGImagePropertyOrientation {
  init(_ o: UIImage.Orientation) {
    switch o {
    case .up: self = .up
    case .upMirrored: self = .upMirrored
    case .down: self = .down
    case .downMirrored: self = .downMirrored
    case .left: self = .left
    case .leftMirrored: self = .leftMirrored
    case .right: self = .right
    case .rightMirrored: self = .rightMirrored
    @unknown default: self = .up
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
