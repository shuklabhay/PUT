import AppIntents
import Foundation

struct QuickAddValueIntent: AppIntent {
    static let description: IntentDescription = IntentDescription("Add one value item to PUT from Spotlight.")
    static let openAppWhenRun: Bool = false
    static let title: LocalizedStringResource = "Quick Add Value"

    static var parameterSummary: some ParameterSummary {
        Summary("\(\.$value) from \(\.$name)")
    }

    @Parameter(title: "Name")
    var name: String

    @Parameter(title: "Value", controlStyle: .field)
    var value: Double

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let trimmedName: String = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            throw QuickAddValueIntentError.nameIsRequired
        }
        guard value > 0 else {
            throw QuickAddValueIntentError.valueMustBeGreaterThanZero
        }

        var state: DashboardState = SharedStore.shared.load()
        state.sources.append(
            WorthSource(
                id: UUID(),
                name: trimmedName,
                amount: value,
                colorHex: SharedConstants.defaultSourceColorHex(for: state.sources.count),
                sortOrder: state.sources.count,
            )
        )
        _ = SharedStore.shared.save(state)
        return .result(dialog: IntentDialog("Added \(value.formatted()) from \(trimmedName)."))
    }
}

struct PUTAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: QuickAddValueIntent(),
            phrases: [
                "Quick add with \(.applicationName)",
                "Add value with \(.applicationName)",
            ],
            shortTitle: "Quick Add",
            systemImageName: "plus.circle.fill"
        )
    }

    static var shortcutTileColor: ShortcutTileColor {
        .blue
    }
}

private enum QuickAddValueIntentError: LocalizedError {
    case nameIsRequired
    case valueMustBeGreaterThanZero

    var errorDescription: String? {
        switch self {
        case .nameIsRequired:
            "Name is required."
        case .valueMustBeGreaterThanZero:
            "Value must be greater than zero."
        }
    }
}
