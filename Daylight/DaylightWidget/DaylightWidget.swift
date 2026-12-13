
import WidgetKit
import SwiftUI

// MARK: - Timeline Provider


struct Provider: TimelineProvider {

    private var targetDate: Date {
        Calendar.current.date(
            from: DateComponents(
                year: 2027,
                month: 4,
                day: 10,
                hour: 9,
                minute: 0
            )
        )!
    }

    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(
            date: Date(),
            targetDate: targetDate
        )
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (SimpleEntry) -> Void
    ) {
        let entry = SimpleEntry(
            date: Date(),
            targetDate: targetDate
        )

        completion(entry)
    }

    func getTimeline(
        in context: Context,
        completion: @escaping (Timeline<SimpleEntry>) -> Void
    ) {
        let currentDate = Date()

        let entry = SimpleEntry(
            date: currentDate,
            targetDate: targetDate
        )

        let nextUpdate = Calendar.current.date(
            byAdding: .minute,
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

    private var timeRemaining: DateComponents {
        guard entry.targetDate > entry.date else {
            return DateComponents(day: 0, hour: 0, minute: 0)
        }

        return Calendar.current.dateComponents(
            [.day, .hour, .minute],
            from: entry.date,
            to: entry.targetDate
        )
    }

    private func countdownUnit(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("COUNTING DOWN TO")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            HStack(spacing: 4) {
                countdownUnit(
                    value: timeRemaining.day ?? 0,
                    label: "DAYS"
                )

                countdownUnit(
                    value: timeRemaining.hour ?? 0,
                    label: "HRS"
                )

                countdownUnit(
                    value: timeRemaining.minute ?? 0,
                    label: "MIN"
                )
            }
            
            Spacer()

            Text("KTU SA KONFERENCIJA")
                .font(.headline)

            Text(entry.targetDate, format: .dateTime.day().month(.wide).year().hour().minute())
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
