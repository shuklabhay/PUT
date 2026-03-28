import Darwin
import Foundation
import WidgetKit

struct SharedStore: @unchecked Sendable {
    static let shared: SharedStore = SharedStore()

    private let fileURL: URL

    init(fileURL: URL = SharedConstants.storageDirectoryURL.appending(path: SharedConstants.dashboardFileName)) {
        self.fileURL = fileURL
    }

    func load(persistInitialState: Bool = true, shouldReloadWidgetOnCreate: Bool = true) -> DashboardState {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            let initial: DashboardState = DashboardState.initial
            if persistInitialState {
                _ = save(initial, shouldReloadWidget: shouldReloadWidgetOnCreate)
            }
            return initial
        }

        guard
            let data: Data = try? Data(contentsOf: fileURL),
            let state: DashboardState = try? JSONDecoder().decode(DashboardState.self, from: data)
        else {
            let initial: DashboardState = DashboardState.initial
            if persistInitialState {
                _ = save(initial, shouldReloadWidget: shouldReloadWidgetOnCreate)
            }
            return initial
        }

        return state
    }

    @discardableResult
    func save(_ state: DashboardState, shouldReloadWidget: Bool = true) -> DashboardState {
        var nextState: DashboardState = normalizedStateForPersistence(state)
        nextState.updatedAt = Date()

        do {
            try FileManager.default.createDirectory(at: SharedConstants.storageDirectoryURL, withIntermediateDirectories: true)
            try JSONEncoder().encode(nextState).write(to: fileURL, options: [.atomic])
            clearQuarantineAttribute(at: SharedConstants.storageDirectoryURL)
            clearQuarantineAttribute(at: fileURL)
            if shouldReloadWidget {
                WidgetCenter.shared.reloadTimelines(ofKind: SharedConstants.widgetKind)
                WidgetCenter.shared.reloadAllTimelines()
            }
            return nextState
        } catch {
            preconditionFailure("Unable to encode dashboard state: \(error.localizedDescription)")
        }
    }

    @discardableResult
    func applyWidgetEditCommand(_ command: WidgetEditCommand) -> DashboardState {
        let calendar: Calendar = .current
        var nextState: DashboardState = load(persistInitialState: false)
        var nextSyncState: WidgetSyncState = normalizedWidgetSyncState(for: nextState)
        var didChange: Bool = false
        let nextSettingsDigest: String = WidgetConfigurationDigester.settingsDigest(
            goal: command.goal,
            startDate: command.startDate,
            endDate: command.endDate,
            calendar: calendar,
        )

        if nextSyncState.settingsDigest != nextSettingsDigest {
            let normalizedStartDate: Date = calendar.startOfDay(for: command.startDate)
            let normalizedEndDate: Date = calendar.startOfDay(for: command.endDate)
            if command.goal > 0 {
                nextState.netWorthGoal = command.goal
            }
            if normalizedEndDate > normalizedStartDate {
                nextState.customRangeStart = normalizedStartDate
                nextState.customRangeEnd = normalizedEndDate
            }
            nextSyncState.settingsDigest = nextSettingsDigest
            didChange = true
        }

        for slotValue in command.quickAddSlots.sorted(by: { left, right in
            left.slotIndex < right.slotIndex
        }) {
            guard nextSyncState.quickAddDigestsBySlot.indices.contains(slotValue.slotIndex) else {
                continue
            }

            if let draft: WidgetQuickAddDraft = slotValue.sanitizedDraft {
                let nextQuickAddDigest: String = WidgetConfigurationDigester.quickAddDigest(for: draft)
                if nextSyncState.quickAddDigestsBySlot[slotValue.slotIndex] != nextQuickAddDigest {
                    nextState.sources.append(
                        WorthSource(
                            id: UUID(),
                            name: draft.name,
                            amount: draft.amount,
                            colorHex: SharedConstants.defaultSourceColorHex(for: nextState.sources.count),
                            sortOrder: nextState.sources.count,
                        )
                    )
                    nextSyncState.quickAddDigestsBySlot[slotValue.slotIndex] = nextQuickAddDigest
                    didChange = true
                }
            } else if !nextSyncState.quickAddDigestsBySlot[slotValue.slotIndex].isEmpty {
                nextSyncState.quickAddDigestsBySlot[slotValue.slotIndex] = ""
                didChange = true
            }
        }

        if nextState.widgetSyncState != nextSyncState {
            nextState.widgetSyncState = nextSyncState
            didChange = true
        }

        if didChange {
            return save(nextState, shouldReloadWidget: false)
        }

        return nextState
    }

    private func normalizedWidgetSyncState(for state: DashboardState) -> WidgetSyncState {
        var nextSyncState: WidgetSyncState = state.widgetSyncState ?? WidgetSyncState.initial
        if nextSyncState.quickAddDigestsBySlot.count != SharedConstants.widgetQuickAddSlotCount {
            nextSyncState.quickAddDigestsBySlot = Array(repeating: "", count: SharedConstants.widgetQuickAddSlotCount)
        }
        return nextSyncState
    }

    private func normalizedStateForPersistence(_ state: DashboardState) -> DashboardState {
        var nextState: DashboardState = state
        var nextSyncState: WidgetSyncState = normalizedWidgetSyncState(for: nextState)
        nextSyncState.settingsDigest = WidgetConfigurationDigester.settingsDigest(
            goal: nextState.netWorthGoal,
            startDate: nextState.customRangeStart,
            endDate: nextState.customRangeEnd,
            calendar: .current,
        )
        nextState.widgetSyncState = nextSyncState
        return nextState
    }

    private func clearQuarantineAttribute(at url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return
        }

        let result: Int32 = removexattr(url.path, "com.apple.quarantine", 0)
        if result == 0 || errno == ENOATTR || errno == EPERM {
            return
        }
    }
}
