import AppIntents
import Foundation

struct PUTWidgetConfigurationIntent: WidgetConfigurationIntent {
    static let description: IntentDescription = IntentDescription("Quickly add one value item from the widget editor.")
    static let title: LocalizedStringResource = "Quick Add"
    static var parameterSummary: some ParameterSummary {
        Summary("Quick Add") {
            \.$quickAddAmount
            \.$quickAddName
        }
    }

    @Parameter(title: "Value", default: 0, controlStyle: .field)
    var quickAddAmount: Double

    @Parameter(title: "Name", default: "")
    var quickAddName: String

    var command: WidgetEditCommand {
        let state: DashboardState = SharedStore.shared.load(persistInitialState: false)
        return WidgetEditCommand(
            endDate: state.customRangeEnd,
            goal: state.netWorthGoal,
            quickAddSlots: [
                WidgetQuickAddSlotValue(amount: quickAddAmount, name: quickAddName, slotIndex: 0),
            ],
            startDate: state.customRangeStart,
        )
    }
}
