import Observation
import SwiftUI

@MainActor
@Observable
final class EditorModel {
    var state: DashboardState
    var validationMessage: String?

    private let store: SharedStore
    private var pendingSaveTask: Task<Void, Never>?

    init(store: SharedStore = .shared) {
        self.store = store
        self.state = store.load()
        self.validationMessage = nil
    }

    var snapshot: WidgetSnapshot {
        WorthProgressCalculator.snapshot(for: state, now: Date())
    }

    func addSource() -> Void {
        state.sources.append(
            WorthSource(
                id: UUID(),
                name: "Source \(state.sources.count + 1)",
                amount: 0,
                colorHex: defaultColorHex(index: state.sources.count),
                sortOrder: state.sources.count,
            )
        )
        persistIfValidImmediately()
    }

    func removeSource(id: UUID) -> Void {
        state.sources.removeAll { source in
            source.id == id
        }
        normalizeSortOrder()
        persistIfValidImmediately()
    }

    func updateGoal(_ goal: Double) -> Void {
        state.netWorthGoal = goal
        schedulePersistIfValid()
    }

    func updateSourceName(id: UUID, name: String) -> Void {
        mutateSource(id: id) { source in
            source.name = name
        }
        schedulePersistIfValid()
    }

    func updateSourceAmount(id: UUID, amount: Double) -> Void {
        mutateSource(id: id) { source in
            source.amount = amount
        }
        schedulePersistIfValid()
    }

    func updateSourceColor(id: UUID, color: Color) -> Void {
        mutateSource(id: id) { source in
            source.colorHex = color.hexString()
        }
        persistIfValidImmediately()
    }

    func updateStartDate(_ date: Date) -> Void {
        state.customRangeStart = date
        persistIfValidImmediately()
    }

    func jumpStartDateToToday() -> Void {
        state.customRangeStart = Calendar.current.startOfDay(for: Date())
        persistIfValidImmediately()
    }

    func updateEndDate(_ date: Date) -> Void {
        state.customRangeEnd = date
        persistIfValidImmediately()
    }

    func reloadFromStore() -> Void {
        pendingSaveTask?.cancel()
        let nextState: DashboardState = store.load(persistInitialState: false, shouldReloadWidgetOnCreate: false)
        if nextState != state {
            state = nextState
            validationMessage = nil
        }
    }

    private func mutateSource(id: UUID, update: (inout WorthSource) -> Void) -> Void {
        guard let index: Int = state.sources.firstIndex(where: { source in
            source.id == id
        }) else {
            return
        }

        update(&state.sources[index])
    }

    private func normalizeSortOrder() -> Void {
        for index in state.sources.indices {
            state.sources[index].sortOrder = index
        }
    }

    private func schedulePersistIfValid() -> Void {
        pendingSaveTask?.cancel()
        pendingSaveTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else {
                return
            }
            persistIfValidImmediately()
        }
    }

    private func persistIfValidImmediately() -> Void {
        pendingSaveTask?.cancel()
        pendingSaveTask = nil
        do {
            try validate(state)
            state = store.save(state)
            validationMessage = nil
        } catch let error as ValidationError {
            validationMessage = error.errorDescription
        } catch {
            validationMessage = error.localizedDescription
        }
    }

    private func validate(_ state: DashboardState) throws -> Void {
        guard state.netWorthGoal > 0 else {
            throw ValidationError.goalMustBeGreaterThanZero
        }
        guard state.sources.allSatisfy({ source in
            source.amount >= 0
        }) else {
            throw ValidationError.sourceAmountsMustBePositive
        }
        guard state.customRangeEnd > state.customRangeStart else {
            throw ValidationError.endDateMustBeAfterStartDate
        }
    }

    private func defaultColorHex(index: Int) -> String {
        SharedConstants.defaultSourceColorHex(for: index)
    }
}

private enum ValidationError: LocalizedError {
    case endDateMustBeAfterStartDate
    case goalMustBeGreaterThanZero
    case sourceAmountsMustBePositive

    var errorDescription: String? {
        switch self {
        case .endDateMustBeAfterStartDate:
            "End date must be after the start date."
        case .goalMustBeGreaterThanZero:
            "Goal must be greater than zero."
        case .sourceAmountsMustBePositive:
            "Value item amounts cannot be negative."
        }
    }
}
