import Foundation

enum WorthProgressCalculator {
    static func snapshot(for state: DashboardState, now: Date, calendar: Calendar = .current) -> WidgetSnapshot {
        let totalValue: Double = state.sources.reduce(0) { partialResult, source in
            partialResult + source.amount
        }
        let valueProgress: Double = normalizedProgress(current: totalValue, goal: state.netWorthGoal)
        return WidgetSnapshot(
            totalValue: totalValue,
            valueProgress: valueProgress,
            valueSegments: valueSegments(sources: state.sources, totalValue: totalValue, goal: state.netWorthGoal, valueProgress: valueProgress),
            yearProgress: yearProgress(now: now, calendar: calendar),
            timeProgress: timeProgress(start: state.customRangeStart, end: state.customRangeEnd, now: now, calendar: calendar),
        )
    }

    static func normalizedProgress(current: Double, goal: Double) -> Double {
        guard goal > 0 else {
            return 0
        }
        return min(max(current / goal, 0), 1)
    }

    static func yearProgress(now: Date, calendar: Calendar) -> Double {
        let yearStart: Date = calendar.date(from: calendar.dateComponents([.year], from: now)) ?? now
        let nextYearStart: Date = calendar.date(byAdding: .year, value: 1, to: yearStart) ?? now
        return intervalProgress(start: yearStart, end: nextYearStart, now: now)
    }

    static func timeProgress(start: Date, end: Date, now: Date, calendar: Calendar) -> Double {
        let normalizedStart: Date = calendar.startOfDay(for: start)
        let normalizedEnd: Date = calendar.startOfDay(for: end)
        let normalizedNow: Date = calendar.startOfDay(for: now)

        guard normalizedEnd >= normalizedStart else {
            return 0
        }
        if normalizedNow < normalizedStart {
            return 0
        }
        if normalizedNow >= normalizedEnd {
            return 1
        }

        let totalDayCount: Int = (calendar.dateComponents([.day], from: normalizedStart, to: normalizedEnd).day ?? 0) + 1
        let elapsedDayCount: Int = (calendar.dateComponents([.day], from: normalizedStart, to: normalizedNow).day ?? 0) + 1
        guard totalDayCount > 0 else {
            return 0
        }

        return min(max(Double(elapsedDayCount) / Double(totalDayCount), 0), 1)
    }

    private static func intervalProgress(start: Date, end: Date, now: Date) -> Double {
        guard end > start else {
            return 0
        }
        if now <= start {
            return 0
        }
        if now >= end {
            return 1
        }
        return min(max(now.timeIntervalSince(start) / end.timeIntervalSince(start), 0), 1)
    }

    private static func valueSegments(sources: [WorthSource], totalValue: Double, goal: Double, valueProgress: Double) -> [WidgetSegment] {
        guard goal > 0, totalValue > 0, valueProgress > 0 else {
            return []
        }
        let denominator: Double = totalValue > goal ? totalValue : goal
        return sources
            .sorted { left, right in
                left.sortOrder < right.sortOrder
            }
            .map { source in
                WidgetSegment(
                    id: source.id,
                    colorHex: source.colorHex,
                    fraction: min(max(source.amount / denominator, 0), 1),
                )
            }
            .filter { segment in
                segment.fraction > 0
            }
    }
}
