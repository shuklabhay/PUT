import AppIntents
import Foundation

struct PUTWidgetConfigurationIntent: WidgetConfigurationIntent {
    static let description: IntentDescription = IntentDescription("Quickly update PUT from the widget editor.")
    static let title: LocalizedStringResource = "PUT Settings"
    static var parameterSummary: some ParameterSummary {
        Summary("Update PUT") {
            \.$goal
            \.$quickAddName1
            \.$quickAddAmount1
            \.$quickAddName2
            \.$quickAddAmount2
            \.$quickAddName3
            \.$quickAddAmount3
            \.$quickAddName4
            \.$quickAddAmount4
            \.$quickAddName5
            \.$quickAddAmount5
        }
    }

    @Parameter(title: "Goal", default: 0, controlStyle: .field)
    var goal: Double

    @Parameter(title: "Quick Add 1 Name", default: "")
    var quickAddName1: String

    @Parameter(title: "Quick Add 1 Amount", default: 0, controlStyle: .field)
    var quickAddAmount1: Double

    @Parameter(title: "Quick Add 2 Name", default: "")
    var quickAddName2: String

    @Parameter(title: "Quick Add 2 Amount", default: 0, controlStyle: .field)
    var quickAddAmount2: Double

    @Parameter(title: "Quick Add 3 Name", default: "")
    var quickAddName3: String

    @Parameter(title: "Quick Add 3 Amount", default: 0, controlStyle: .field)
    var quickAddAmount3: Double

    @Parameter(title: "Quick Add 4 Name", default: "")
    var quickAddName4: String

    @Parameter(title: "Quick Add 4 Amount", default: 0, controlStyle: .field)
    var quickAddAmount4: Double

    @Parameter(title: "Quick Add 5 Name", default: "")
    var quickAddName5: String

    @Parameter(title: "Quick Add 5 Amount", default: 0, controlStyle: .field)
    var quickAddAmount5: Double

    var command: WidgetEditCommand {
        let state: DashboardState = SharedStore.shared.load(persistInitialState: false)
        return WidgetEditCommand(
            endDate: state.customRangeEnd,
            goal: goal,
            quickAddSlots: [
                WidgetQuickAddSlotValue(amount: quickAddAmount1, name: quickAddName1, slotIndex: 0),
                WidgetQuickAddSlotValue(amount: quickAddAmount2, name: quickAddName2, slotIndex: 1),
                WidgetQuickAddSlotValue(amount: quickAddAmount3, name: quickAddName3, slotIndex: 2),
                WidgetQuickAddSlotValue(amount: quickAddAmount4, name: quickAddName4, slotIndex: 3),
                WidgetQuickAddSlotValue(amount: quickAddAmount5, name: quickAddName5, slotIndex: 4),
            ],
            startDate: state.customRangeStart,
        )
    }
}
