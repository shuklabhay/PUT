import SwiftUI
import WidgetKit

struct PUTEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct PUTProvider: TimelineProvider {
    func placeholder(in context: Context) -> PUTEntry {
        PUTEntry(date: Date(), snapshot: WidgetSnapshot.preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (PUTEntry) -> Void) -> Void {
        let state: DashboardState = SharedStore.shared.load()
        completion(PUTEntry(date: Date(), snapshot: WorthProgressCalculator.snapshot(for: state, now: Date())))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PUTEntry>) -> Void) -> Void {
        let now: Date = Date()
        let state: DashboardState = SharedStore.shared.load()
        let entry: PUTEntry = PUTEntry(date: now, snapshot: WorthProgressCalculator.snapshot(for: state, now: now))
        let nextRefresh: Date = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0, second: 5),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(60 * 60)

        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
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
        .description("Tracks value and time progress.")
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
