import SwiftUI
import WidgetKit

@main
struct ForkcastWidgets: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "ForkcastDay", provider: DayProvider()) { DayView(entry: $0) }
      .configurationDisplayName("Today’s plate")
      .description("Calories and protein left, and how the day is going.")
      .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
  }
}

struct DayEntry: TimelineEntry {
  let date: Date
  /// Nil until the app has been set up.
  let day: DaySnapshot?
}

struct DayProvider: TimelineProvider {
  func placeholder(in context: Context) -> DayEntry { DayEntry(date: .now, day: .sample) }

  func getSnapshot(in context: Context, completion: @escaping (DayEntry) -> Void) {
    completion(DayEntry(date: .now, day: DaySnapshot.load()?.on(.now) ?? (context.isPreview ? .sample : nil)))
  }

  /// Now, and an empty plate from midnight. The app reloads it on every change.
  func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>) -> Void) {
    let day = DaySnapshot.load()
    let midnight = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now)
    completion(Timeline(entries: [DayEntry(date: .now, day: day?.on(.now)), DayEntry(date: midnight, day: day?.on(midnight))], policy: .after(midnight.addingTimeInterval(3600))))
  }
}

/// The app's colors, dark and light.
struct Palette {
  let bg, raised, ink, soft, accent, onAccent, protein, track: Color
  init(_ scheme: ColorScheme) {
    let dark = scheme == .dark
    func c(_ d: UInt32, _ l: UInt32) -> Color {
      let v = dark ? d : l
      return Color(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
    bg = c(0x1C1416, 0xFFF7EC)
    raised = c(0x392B2D, 0xF7EAD9)
    ink = c(0xFFF4E6, 0x2A1B17)
    soft = c(0xD3C0B4, 0x67534A)
    accent = c(0xFF7D52, 0xC23F17)
    onAccent = c(0x2A0E06, 0xFFFFFF)
    protein = c(0x9DB2FF, 0x3F5BD0)
    track = c(0x392B2D, 0xF0DFC9)
  }
}

struct DayView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme
  let entry: DayEntry

  var body: some View {
    let p = Palette(scheme)
    if #available(iOS 17.0, *) {
      content(p).containerBackground(for: .widget) { p.bg }
    } else if family == .systemSmall || family == .systemMedium {
      content(p).padding().frame(maxWidth: .infinity, maxHeight: .infinity).background(p.bg)
    } else {
      content(p)
    }
  }

  @ViewBuilder private func content(_ p: Palette) -> some View {
    if let day = entry.day {
      switch family {
      case .systemMedium: Medium(day: day, p: p)
      case .accessoryCircular: Circular(day: day)
      case .accessoryRectangular: Rectangular(day: day)
      case .accessoryInline: Text(day.headline)
      default: Plate(day: day, p: p).widgetURL(URL(string: "forkcast://log"))
      }
    } else {
      Text(family == .accessoryCircular ? "Set up" : "Open Forkcast once to set your table.")
        .font(.system(.footnote, design: .rounded).weight(.semibold))
        .multilineTextAlignment(.center)
        .foregroundStyle(p.soft)
    }
  }
}

extension DaySnapshot {
  /// Within 5% over is on target, as in the app.
  private var onTarget: Bool { left <= 0 && eaten <= target * 1.05 }
  var number: String { (onTarget ? eaten : abs(left)).rounded().formatted(.number.precision(.fractionLength(0))) }
  var unit: String { onTarget ? "on target" : left >= 0 ? "kcal left" : "kcal over" }
  var headline: String { "\(number) \(unit)" }
  var spoken: String { "\(headline). \(Int(proteinLeft.rounded())) grams of protein left. \(line)." }
}

/// The plate from Today: its rim fills as the day does.
struct Plate: View {
  let day: DaySnapshot
  let p: Palette
  private static let rim = Color(red: 1, green: 0.945, blue: 0.87)
  private static let well = Color(red: 0.95, green: 0.88, blue: 0.78)
  private static let ink = Color(red: 0.165, green: 0.106, blue: 0.09)
  private static let inkSoft = Color(red: 0.36, green: 0.27, blue: 0.23)

  var body: some View {
    ZStack {
      Circle().stroke(p.track, lineWidth: 9)
      Circle().trim(from: 0, to: day.progress)
        .stroke(p.accent, style: StrokeStyle(lineWidth: 9, lineCap: .round))
        .rotationEffect(.degrees(-90))
      // The dish itself, the same cream in light and dark.
      Circle().fill(Self.rim).padding(9)
      Circle().fill(Self.well).padding(18)
      VStack(spacing: -1) {
        Text(day.number)
          .font(.system(size: 32, weight: .heavy, design: .rounded))
          .foregroundStyle(Self.ink)
          .minimumScaleFactor(0.5)
          .lineLimit(1)
        Text(day.unit).font(.system(.caption, design: .rounded).weight(.bold)).foregroundStyle(Self.inkSoft).lineLimit(1).minimumScaleFactor(0.7)
      }
      .padding(22)
    }
    .padding(5)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(day.spoken)
  }
}

struct Medium: View {
  let day: DaySnapshot
  let p: Palette

  var body: some View {
    HStack(spacing: 16) {
      Plate(day: day, p: p)
      VStack(alignment: .leading, spacing: 6) {
        Text(day.line).font(.system(.headline, design: .rounded)).foregroundStyle(p.ink).lineLimit(2).minimumScaleFactor(0.8)
        Text(day.proteinLeft > 0 ? "\(Int(day.proteinLeft.rounded())) g protein left" : "Protein reached")
          .font(.system(.subheadline, design: .rounded)).foregroundStyle(p.soft)
        GeometryReader { box in
          ZStack(alignment: .leading) {
            Capsule().fill(p.track)
            Capsule().fill(p.protein).frame(width: box.size.width * (day.proteinTarget <= 0 ? 0 : min(1, day.protein / day.proteinTarget)))
          }
        }
        .frame(height: 7)
        Spacer(minLength: 0)
        HStack(spacing: 8) {
          button("Log", "plus", "log", p.accent, p.onAccent)
          button("Paste", "doc.on.clipboard", "paste", p.raised, p.ink)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }

  private func button(_ title: String, _ icon: String, _ link: String, _ back: Color, _ ink: Color) -> some View {
    Link(destination: URL(string: "forkcast://\(link)")!) {
      Label(title, systemImage: icon)
        .font(.system(.footnote, design: .rounded).weight(.bold))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .foregroundStyle(ink)
        .frame(maxWidth: .infinity, minHeight: 36)
        .background(back, in: Capsule())
    }
  }
}

struct Circular: View {
  let day: DaySnapshot
  var body: some View {
    Gauge(value: day.progress) {
      Text("kcal")
    } currentValueLabel: {
      Text(day.number).minimumScaleFactor(0.5)
    }
    .gaugeStyle(.accessoryCircularCapacity)
    .accessibilityLabel(day.spoken)
    .widgetURL(URL(string: "forkcast://log"))
  }
}

struct Rectangular: View {
  let day: DaySnapshot
  var body: some View {
    VStack(alignment: .leading, spacing: 1) {
      Text(day.headline).font(.system(.headline, design: .rounded)).widgetAccentable()
      Text(day.proteinLeft > 0 ? "\(Int(day.proteinLeft.rounded())) g protein left" : "Protein reached")
      Text(day.line).foregroundStyle(.secondary)
    }
    .font(.system(.footnote, design: .rounded))
    .lineLimit(1)
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(day.spoken)
    .widgetURL(URL(string: "forkcast://log"))
  }
}
