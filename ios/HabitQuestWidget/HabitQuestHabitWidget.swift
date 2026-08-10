import SwiftUI
import WidgetKit

private let habitAppGroup = "group.com.habitquest.app"
private let habitSnapshotKey = "snapshot_v1"

private struct HabitSnapshotBundle: Decodable {
  let schemaVersion: Int
  let habits: [HabitSnapshot]
}

private struct HabitSnapshot: Decodable {
  let habitId: String
  let title: String
  let progress: Double
  let streak: Int
  let openRoute: String
  let completeRoute: String?
}

private struct HabitEntry: TimelineEntry {
  let date: Date
  let habit: HabitSnapshot?
}

private struct HabitProvider: TimelineProvider {
  func placeholder(in context: Context) -> HabitEntry {
    HabitEntry(
      date: Date(),
      habit: HabitSnapshot(
        habitId: "preview",
        title: "Morning walk",
        progress: 0.75,
        streak: 4,
        openRoute: "/habit/preview",
        completeRoute: "/complete/preview"
      )
    )
  }

  func getSnapshot(in context: Context, completion: @escaping (HabitEntry) -> Void) {
    completion(HabitEntry(date: Date(), habit: loadSnapshot()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<HabitEntry>) -> Void) {
    completion(Timeline(entries: [HabitEntry(date: Date(), habit: loadSnapshot())], policy: .never))
  }

  private func loadSnapshot() -> HabitSnapshot? {
    guard
      let value = UserDefaults(suiteName: habitAppGroup)?.string(forKey: habitSnapshotKey),
      let data = value.data(using: .utf8),
      let snapshot = try? JSONDecoder().decode(HabitSnapshotBundle.self, from: data),
      snapshot.schemaVersion == 1
    else {
      return nil
    }
    return snapshot.habits.first
  }
}

private struct HabitWidgetView: View {
  let entry: HabitEntry

  var body: some View {
    if #available(iOSApplicationExtension 17.0, *) {
      content.containerBackground(for: .widget) { background }
    } else {
      content.background(background)
    }
  }

  private var content: some View {
    VStack(alignment: .leading, spacing: 8) {
      if let habit = entry.habit {
        Text(habit.title)
          .font(.headline)
          .foregroundColor(.primary)
          .lineLimit(2)
        Text(percentText(for: habit))
          .font(.title2.bold())
          .foregroundColor(accent)
        ProgressView(value: habit.progress, total: 1)
          .accentColor(accent)
        Text(
          String.localizedStringWithFormat(
            NSLocalizedString("habit_widget_streak", comment: "Habit streak"),
            habit.streak
          )
        )
        .font(.caption2)
        .foregroundColor(.secondary)
        if #available(iOSApplicationExtension 17.0, *),
          let route = habit.completeRoute,
          let url = URL(string: "habitquest://app\(route)")
        {
          Link("widget_complete", destination: url)
            .font(.caption.bold())
        }
      } else {
        Text("habit_widget_no_habit")
          .font(.headline)
          .foregroundColor(.primary)
        Text("widget_open_to_sync")
          .font(.subheadline.bold())
          .foregroundColor(accent)
      }
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .widgetURL(widgetURL)
  }

  private var accent: Color {
    Color(red: 0.42, green: 0.36, blue: 0.91)
  }

  private var background: some View {
    Color(UIColor.secondarySystemBackground)
  }

  private var widgetURL: URL? {
    guard let route = entry.habit?.openRoute else {
      return URL(string: "habitquest://app/today")
    }
    return URL(string: "habitquest://app\(route)")
  }

  private func percentText(for habit: HabitSnapshot) -> String {
    let percentage = Int((habit.progress * 100).rounded()).clamped(to: 0...100)
    return String.localizedStringWithFormat(
      NSLocalizedString("widget_percent_complete", comment: "Habit percentage"),
      percentage
    )
  }
}

private extension Comparable {
  func clamped(to limits: ClosedRange<Self>) -> Self {
    min(max(self, limits.lowerBound), limits.upperBound)
  }
}

struct HabitQuestHabitWidget: Widget {
  let kind = "HabitQuestHabitWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: HabitProvider()) { entry in
      HabitWidgetView(entry: entry)
    }
    .configurationDisplayName("habit_widget_display_name")
    .description("habit_widget_description")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
