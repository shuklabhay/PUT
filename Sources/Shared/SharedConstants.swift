import Foundation

enum SharedConstants {
    static let dashboardFileName: String = "dashboard_state.json"
    static let storageDirectoryName: String = "PUTData"
    static let widgetQuickAddSlotCount: Int = 5
    static let widgetKind: String = "PUTWidget"

    static var storageDirectoryURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appending(path: "Downloads", directoryHint: .isDirectory)
            .appending(path: storageDirectoryName, directoryHint: .isDirectory)
    }

    static func defaultSourceColorHex(for index: Int) -> String {
        ["34C759", "0A84FF", "FF9500", "FF2D55", "AF52DE", "64D2FF"][index % 6]
    }
}
