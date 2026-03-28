import Observation
import SwiftUI

@MainActor
@Observable
final class EditorModel {
    var state: DashboardState
    var validationMessage: String?

    private let store: SharedStore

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
        persistIfValid()
    }

    func removeSource(id: UUID) -> Void {
        state.sources.removeAll { source in
            source.id == id
        }
        normalizeSortOrder()
        persistIfValid()
    }

    func updateGoal(_ goal: Double) -> Void {
        state.netWorthGoal = goal
        persistIfValid()
    }

    func updateSourceName(id: UUID, name: String) -> Void {
        mutateSource(id: id) { source in
            source.name = name
        }
        persistIfValid()
    }

    func updateSourceAmount(id: UUID, amount: Double) -> Void {
        mutateSource(id: id) { source in
            source.amount = amount
        }
        persistIfValid()
    }

    func updateSourceColor(id: UUID, color: Color) -> Void {
        mutateSource(id: id) { source in
            source.colorHex = color.hexString()
        }
        persistIfValid()
    }

    func updateStartDate(_ date: Date) -> Void {
        state.customRangeStart = date
        persistIfValid()
    }

    func jumpStartDateToToday() -> Void {
        state.customRangeStart = Calendar.current.startOfDay(for: Date())
        persistIfValid()
    }

    func updateEndDate(_ date: Date) -> Void {
        state.customRangeEnd = date
        persistIfValid()
    }

    func reloadFromStore() -> Void {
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

    private func persistIfValid() -> Void {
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
