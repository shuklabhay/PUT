import AppIntents
import Foundation

struct PUTWidgetConfigurationIntent: WidgetConfigurationIntent {
    static let description: IntentDescription = IntentDescription("Quickly update PUT from the widget editor.")
    static let title: LocalizedStringResource = "PUT Settings"
    static var parameterSummary: some ParameterSummary {
        Summary("Update PUT") {
            \.$goal
            \.$startDate
            \.$endDate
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

    @Parameter(title: "Goal", controlStyle: .field)
    var goal: Double?

    @Parameter(title: "Start Date")
    var startDate: Date?

    @Parameter(title: "End Date")
    var endDate: Date?

    @Parameter(title: "Quick Add 1 Name")
    var quickAddName1: String?

    @Parameter(title: "Quick Add 1 Amount", controlStyle: .field)
    var quickAddAmount1: Double?

    @Parameter(title: "Quick Add 2 Name")
    var quickAddName2: String?

    @Parameter(title: "Quick Add 2 Amount", controlStyle: .field)
    var quickAddAmount2: Double?

    @Parameter(title: "Quick Add 3 Name")
    var quickAddName3: String?

    @Parameter(title: "Quick Add 3 Amount", controlStyle: .field)
    var quickAddAmount3: Double?

    @Parameter(title: "Quick Add 4 Name")
    var quickAddName4: String?

    @Parameter(title: "Quick Add 4 Amount", controlStyle: .field)
    var quickAddAmount4: Double?

    @Parameter(title: "Quick Add 5 Name")
    var quickAddName5: String?

    @Parameter(title: "Quick Add 5 Amount", controlStyle: .field)
    var quickAddAmount5: Double?

    init() {
        let state: DashboardState = SharedStore.shared.load(persistInitialState: false)
        self.goal = state.netWorthGoal
        self.startDate = state.customRangeStart
        self.endDate = state.customRangeEnd
        self.quickAddName1 = nil
        self.quickAddAmount1 = nil
        self.quickAddName2 = nil
        self.quickAddAmount2 = nil
        self.quickAddName3 = nil
        self.quickAddAmount3 = nil
        self.quickAddName4 = nil
        self.quickAddAmount4 = nil
        self.quickAddName5 = nil
        self.quickAddAmount5 = nil
    }

    var command: WidgetEditCommand {
        let state: DashboardState = SharedStore.shared.load(persistInitialState: false)
        return WidgetEditCommand(
            endDate: endDate ?? state.customRangeEnd,
            goal: goal ?? state.netWorthGoal,
            quickAddSlots: [
                WidgetQuickAddSlotValue(amount: quickAddAmount1 ?? 0, name: quickAddName1 ?? "", slotIndex: 0),
                WidgetQuickAddSlotValue(amount: quickAddAmount2 ?? 0, name: quickAddName2 ?? "", slotIndex: 1),
                WidgetQuickAddSlotValue(amount: quickAddAmount3 ?? 0, name: quickAddName3 ?? "", slotIndex: 2),
                WidgetQuickAddSlotValue(amount: quickAddAmount4 ?? 0, name: quickAddName4 ?? "", slotIndex: 3),
                WidgetQuickAddSlotValue(amount: quickAddAmount5 ?? 0, name: quickAddName5 ?? "", slotIndex: 4),
            ],
            startDate: startDate ?? state.customRangeStart,
        )
    }
}
