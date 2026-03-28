import Foundation

struct WorthSource: Codable, Equatable, Identifiable {
    let id: UUID
    var name: String
    var amount: Double
    var colorHex: String
    var sortOrder: Int
}

struct DashboardState: Codable, Equatable {
    var netWorthGoal: Double
    var sources: [WorthSource]
    var customRangeStart: Date
    var customRangeEnd: Date
    var updatedAt: Date

    static var initial: DashboardState {
        DashboardState(
            netWorthGoal: 100_000,
            sources: [
                WorthSource(id: UUID(), name: "Cash", amount: 25_000, colorHex: "34C759", sortOrder: 0),
                WorthSource(id: UUID(), name: "Brokerage", amount: 15_000, colorHex: "0A84FF", sortOrder: 1),
                WorthSource(id: UUID(), name: "Retirement", amount: 10_000, colorHex: "FF9500", sortOrder: 2),
            ],
            customRangeStart: Calendar.current.startOfDay(for: Date()),
            customRangeEnd: Calendar.current.date(byAdding: .day, value: 90, to: Calendar.current.startOfDay(for: Date())) ?? Date(),
            updatedAt: Date(),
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
