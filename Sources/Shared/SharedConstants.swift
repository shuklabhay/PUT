import Foundation

enum SharedConstants {
    static let dashboardFileName: String = "dashboard_state.json"
    static let storageDirectoryName: String = "PUTData"
    static let widgetKind: String = "PUTWidget"

    static var storageDirectoryURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appending(path: "Downloads", directoryHint: .isDirectory)
            .appending(path: storageDirectoryName, directoryHint: .isDirectory)
    }
}
