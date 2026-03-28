import AppIntents
import SwiftUI
import WidgetKit

struct PUTEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct PUTProvider: AppIntentTimelineProvider {
    typealias Intent = PUTWidgetConfigurationIntent

    func recommendations() -> [AppIntentRecommendation<PUTWidgetConfigurationIntent>] {
        var intent: PUTWidgetConfigurationIntent = PUTWidgetConfigurationIntent()
        let state: DashboardState = SharedStore.shared.load(persistInitialState: false)

        intent.goal = state.netWorthGoal
        intent.startDate = state.customRangeStart
        intent.endDate = state.customRangeEnd

        return [
            AppIntentRecommendation(intent: intent, description: "Current PUT"),
        ]
    }

    func placeholder(in context: Context) -> PUTEntry {
        let state: DashboardState = SharedStore.shared.load(persistInitialState: false)
        return PUTEntry(date: Date(), snapshot: WorthProgressCalculator.snapshot(for: state, now: Date()))
    }

    func snapshot(for configuration: PUTWidgetConfigurationIntent, in context: Context) async -> PUTEntry {
        entry(for: configuration, date: Date())
    }

    func timeline(for configuration: PUTWidgetConfigurationIntent, in context: Context) async -> Timeline<PUTEntry> {
        let now: Date = Date()
        let entry: PUTEntry = entry(for: configuration, date: now)
        let nextRefresh: Date = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0, second: 5),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(60 * 60)

        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }

    private func entry(for configuration: PUTWidgetConfigurationIntent, date: Date) -> PUTEntry {
        let state: DashboardState = SharedStore.shared.applyWidgetEditCommand(configuration.command)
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
        AppIntentConfiguration(kind: SharedConstants.widgetKind, intent: PUTWidgetConfigurationIntent.self, provider: PUTProvider()) { entry in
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
