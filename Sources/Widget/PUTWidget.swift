import SwiftUI
import WidgetKit

struct PUTEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct PUTProvider: TimelineProvider {
    func placeholder(in context: Context) -> PUTEntry {
        entry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (PUTEntry) -> Void) -> Void {
        completion(entry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PUTEntry>) -> Void) -> Void {
        let now: Date = Date()
        let entry: PUTEntry = entry(date: now)
        let nextRefresh: Date = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0, second: 5),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(60 * 60)

        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func entry(date: Date) -> PUTEntry {
        let state: DashboardState = SharedStore.shared.load(persistInitialState: false)
        return PUTEntry(date: date, snapshot: WorthProgressCalculator.snapshot(for: state, now: date))
    }
}

struct PUTWidgetEntryView: View {
    let entry: PUTProvider.Entry

    var body: some View {
        WidgetCardView(snapshot: entry.snapshot)
            .widgetURL(URL(string: "put://editor"))
            .containerBackground(for: .widget) {
                Color.white
            }
    }
}

struct PUTWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: SharedConstants.widgetKind, provider: PUTProvider()) { entry in
            PUTWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("PUT")
        .description("Tracks value, year progress, and goal progress.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

@main
struct PUTWidgetBundle: WidgetBundle {
    var body: some Widget {
        PUTWidget()
    }
}
