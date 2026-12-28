import Foundation

/// What the app tells its widgets. Lives in the App Group on this iPhone only.
struct DaySnapshot: Codable {
  static let group = "group.com.hassan.forkcast"
  static let key = "day"
  static let sharedText = "shared"
  static var store: UserDefaults? { UserDefaults(suiteName: group) }

  /// Calendar day as yyyymmdd.
  var day: Int
  var target: Double
  var eaten: Double
  var protein: Double
  var proteinTarget: Double
  /// "On course for a win", "Win", "Rest day"…
  var line: String
  var closed: Bool

  var left: Double { target - eaten }
  var progress: Double { target <= 0 ? 0 : min(1, max(0, eaten / target)) }
  var proteinLeft: Double { max(0, proteinTarget - protein) }

  static func load() -> DaySnapshot? {
    guard let data = store?.string(forKey: key)?.data(using: .utf8) else { return nil }
    return try? JSONDecoder().decode(DaySnapshot.self, from: data)
  }

  /// The same person on a new day: the plate is empty again.
  func on(_ date: Date) -> DaySnapshot {
    let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
    let today = (c.year ?? 0) * 10000 + (c.month ?? 0) * 100 + (c.day ?? 0)
    if today == day { return self }
    return DaySnapshot(day: today, target: target, eaten: 0, protein: 0, proteinTarget: proteinTarget, line: "A fresh plate", closed: false)
  }

  static let sample = DaySnapshot(day: 0, target: 2050, eaten: 1210, protein: 96, proteinTarget: 150, line: "On course for a win", closed: false)
}
