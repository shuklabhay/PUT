import Foundation

struct WorthSource: Codable, Equatable, Identifiable {
    let id: UUID
    var name: String
    var amount: Double
    var colorHex: String
    var sortOrder: Int
}

struct WidgetSyncState: Codable, Equatable {
    var quickAddDigestsBySlot: [String]
    var settingsDigest: String?

    static var initial: WidgetSyncState {
        WidgetSyncState(
            quickAddDigestsBySlot: Array(repeating: "", count: SharedConstants.widgetQuickAddSlotCount),
            settingsDigest: nil,
        )
    }
}

struct DashboardState: Codable, Equatable {
    var netWorthGoal: Double
    var sources: [WorthSource]
    var customRangeStart: Date
    var customRangeEnd: Date
    var updatedAt: Date
    var widgetSyncState: WidgetSyncState?

    static var initial: DashboardState {
        DashboardState(
            netWorthGoal: 100_000,
            sources: [
                WorthSource(id: UUID(), name: "Cash", amount: 25_000, colorHex: "34C759", sortOrder: 0),
            ],
            customRangeStart: Calendar.current.startOfDay(for: Date()),
            customRangeEnd: Calendar.current.date(byAdding: .day, value: 90, to: Calendar.current.startOfDay(for: Date())) ?? Date(),
            updatedAt: Date(),
            widgetSyncState: WidgetSyncState.initial,
        )
    }
}

struct WidgetSegment: Equatable, Identifiable {
    let id: UUID
    let colorHex: String
    let fraction: Double
}

struct WidgetSnapshot: Equatable {
    let totalValue: Double
    let valueProgress: Double
    let valueSegments: [WidgetSegment]
    let yearProgress: Double
    let timeProgress: Double

    static var preview: WidgetSnapshot {
        WorthProgressCalculator.snapshot(for: DashboardState.initial, now: Date())
    }
}
