import AVFoundation
import Flutter

/// Plays one short sound many times a second, each time at its own volume: the wheel clicks.
/// It mixes with the music of the user and keeps to the silent switch.
final class TickSound {
  private let engine = AVAudioEngine()
  /// A few in turn, so that a click does not cut off the one before.
  private let players = (0..<4).map { _ in AVAudioPlayerNode() }
  private var buffer: AVAudioPCMBuffer?
  private var next = 0
  private var isOpen = false
  /// Starting the audio takes a while: never on the main thread.
  private let queue = DispatchQueue(label: "dev.vladsemeniuk.whocleans.tick", qos: .userInteractive)

  static func register(with registrar: FlutterPluginRegistrar) {
    let sound = TickSound()
    FlutterMethodChannel(
      name: "dev.vladsemeniuk.whocleans/tick",
      binaryMessenger: registrar.messenger()
    ).setMethodCallHandler { call, result in
      switch call.method {
      case "open":
        let key = registrar.lookupKey(forAsset: call.arguments as! String)
        sound.queue.async { sound.open(Bundle.main.path(forResource: key, ofType: nil)) }
      case "tick":
        let volume = Float(call.arguments as! Double)
        sound.queue.async { sound.tick(volume) }
      case "close":
        sound.queue.async { sound.close() }
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
  }

  private func open(_ path: String?) {
    if buffer == nil {
      guard let path, let file = try? AVAudioFile(forReading: URL(fileURLWithPath: path)),
        let sound = AVAudioPCMBuffer(
          pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)),
        (try? file.read(into: sound)) != nil
      else { return }
      for player in players {
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: sound.format)
      }
      buffer = sound
    }
    isOpen = true
    try? AVAudioSession.sharedInstance().setCategory(.ambient)
    try? engine.start()
  }

  private func tick(_ volume: Float) {
    guard isOpen, let buffer else { return }
    // A phone call or other headphones stop it.
    if !engine.isRunning { try? engine.start() }
    guard engine.isRunning else { return }
    let player = players[next]
    next = (next + 1) % players.count
    player.volume = volume
    player.scheduleBuffer(buffer, at: nil, options: .interrupts)
    player.play()
  }

  private func close() {
    isOpen = false
    players.forEach { $0.stop() }
    engine.stop()
  }
}
