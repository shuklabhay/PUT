import CryptoKit
import Foundation

struct WidgetQuickAddDraft: Equatable {
    let amount: Double
    let name: String
    let slotIndex: Int
}

struct WidgetQuickAddSlotValue: Equatable {
    let amount: Double
    let name: String
    let slotIndex: Int

    var sanitizedDraft: WidgetQuickAddDraft? {
        let trimmedName: String = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, amount > 0 else {
            return nil
        }
        return WidgetQuickAddDraft(amount: amount, name: trimmedName, slotIndex: slotIndex)
    }
}

struct WidgetEditCommand: Equatable {
    let endDate: Date
    let goal: Double
    let quickAddSlots: [WidgetQuickAddSlotValue]
    let startDate: Date
}

enum WidgetConfigurationDigester {
    static func quickAddDigest(for draft: WidgetQuickAddDraft) -> String {
        sha256("\(draft.slotIndex)|\(normalizedAmountString(draft.amount))|\(draft.name)")
    }

    static func settingsDigest(goal: Double, startDate: Date, endDate: Date, calendar: Calendar = .current) -> String {
        let normalizedStartDate: Int = Int(calendar.startOfDay(for: startDate).timeIntervalSinceReferenceDate)
        let normalizedEndDate: Int = Int(calendar.startOfDay(for: endDate).timeIntervalSinceReferenceDate)
        return sha256("\(normalizedAmountString(goal))|\(normalizedStartDate)|\(normalizedEndDate)")
    }

    private static func normalizedAmountString(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    private static func sha256(_ value: String) -> String {
        SHA256.hash(data: Data(value.utf8)).compactMap { byte in
            String(format: "%02x", byte)
        }.joined()
    }
}
