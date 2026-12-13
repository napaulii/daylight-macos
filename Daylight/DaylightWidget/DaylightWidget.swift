
import WidgetKit
import SwiftUI

// MARK: - Timeline Provider

struct Provider: TimelineProvider {

    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(
            date: Date(),
            targetDate: Date().addingTimeInterval(86400 * 42)
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        let entry = SimpleEntry(
            date: Date(),
            targetDate: Date().addingTimeInterval(86400 * 42)
        )

        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {

        let currentDate = Date()

        let targetDate = Calendar.current.date(
            from: DateComponents(
                year: 2027,
                month: 1,
                day: 1
            )
        )!

        let entry = SimpleEntry(
            date: currentDate,
            targetDate: targetDate
        )

        let nextUpdate = Calendar.current.date(
            byAdding: .hour,
            value: 1,
            to: currentDate
        )!

        let timeline = Timeline(
            entries: [entry],
            policy: .after(nextUpdate)
        )

        completion(timeline)
    }
}

// MARK: - Widget Data

struct SimpleEntry: TimelineEntry {
    let date: Date
    let targetDate: Date
}

// MARK: - Widget Interface

struct DaylightWidgetEntryView: View {

    var entry: Provider.Entry

    private var daysRemaining: Int {
        max(
            0,
            Calendar.current.dateComponents(
                [.day],
                from: Date(),
                to: entry.targetDate
            ).day ?? 0
        )
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("COUNTING DOWN TO")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            Text("\(daysRemaining)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .contentTransition(.numericText())

            Text("DAYS LEFT")
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()

            Text("New Year 🎆")
                .font(.headline)

            Text(entry.targetDate, format: .dateTime.day().month(.wide).year())
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - Widget Configuration

struct DaylightWidget: Widget {

    let kind: String = "DaylightWidget"

    var body: some WidgetConfiguration {

        StaticConfiguration(kind: kind, provider: Provider()) { entry in

            DaylightWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Daylight")
        .description("Count down to your next big day.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
