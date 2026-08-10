import SwiftUI
import WidgetKit

private let appGroup = "group.com.habitquest.app"
private let snapshotKey = "snapshot_v1"

private struct SnapshotBundle: Decodable {
  let schemaVersion: Int
  let daily: DailySnapshot
}

private struct DailySnapshot: Decodable {
  let logicalDate: String
  let completedHabits: Int
  let totalHabits: Int
  let percentage: Int
}

private struct DailyEntry: TimelineEntry {
  let date: Date
  let daily: DailySnapshot?
}

private struct DailyProvider: TimelineProvider {
  func placeholder(in context: Context) -> DailyEntry {
    DailyEntry(
      date: Date(),
      daily: DailySnapshot(
        logicalDate: "",
        completedHabits: 2,
        totalHabits: 4,
        percentage: 50
      )
    )
  }

  func getSnapshot(in context: Context, completion: @escaping (DailyEntry) -> Void) {
    completion(DailyEntry(date: Date(), daily: loadSnapshot()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<DailyEntry>) -> Void) {
    completion(Timeline(entries: [DailyEntry(date: Date(), daily: loadSnapshot())], policy: .never))
  }

  private func loadSnapshot() -> DailySnapshot? {
    guard
      let value = UserDefaults(suiteName: appGroup)?.string(forKey: snapshotKey),
      let data = value.data(using: .utf8),
      let snapshot = try? JSONDecoder().decode(SnapshotBundle.self, from: data),
      snapshot.schemaVersion == 1
    else {
      return nil
    }
    return snapshot.daily
  }
}

private struct DailyWidgetView: View {
  let entry: DailyEntry

  var body: some View {
    if #available(iOSApplicationExtension 17.0, *) {
      content.containerBackground(for: .widget) { background }
    } else {
      content.background(background)
    }
  }

  private var content: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("widget_daily_progress")
        .font(.caption.bold())
        .foregroundColor(.primary)
      if let daily = entry.daily {
        Text(
          String.localizedStringWithFormat(
            NSLocalizedString("widget_percent_complete", comment: "Daily percentage"),
            daily.percentage
          )
        )
        .font(.title2.bold())
        .foregroundColor(Color(red: 0.42, green: 0.36, blue: 0.91))
        ProgressView(value: Double(daily.percentage), total: 100)
          .accentColor(Color(red: 0.42, green: 0.36, blue: 0.91))
        Text(
          String.localizedStringWithFormat(
            NSLocalizedString("widget_habits_completed", comment: "Completed habit count"),
            daily.completedHabits,
            daily.totalHabits
          )
        )
        .font(.caption2)
        .foregroundColor(.secondary)
        .lineLimit(1)
      } else {
        Text("widget_open_to_sync")
          .font(.headline)
          .foregroundColor(Color(red: 0.42, green: 0.36, blue: 0.91))
      }
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .widgetURL(URL(string: "habitquest://today"))
  }

  private var background: some View {
    Color(UIColor.secondarySystemBackground)
  }
}

@main
struct HabitQuestDailyWidget: Widget {
  let kind = "HabitQuestDailyWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: DailyProvider()) { entry in
      DailyWidgetView(entry: entry)
    }
    .configurationDisplayName("widget_display_name")
    .description("widget_description")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
