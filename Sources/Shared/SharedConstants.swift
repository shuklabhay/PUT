import Foundation

enum SharedConstants {
    static let dashboardFileName: String = "dashboard_state.json"
    static let dashboardDidChangeNotificationName: String = "local.put.app.dashboardDidChange"
    static let legacyStorageDirectoryName: String = "PUTSharedData"
    static let storageDirectoryName: String = "PUT"
    static let widgetKind: String = "PUTWidget"

    static var legacyStorageDirectoryURL: URL {
        guard let downloadsURL: URL = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first else {
            preconditionFailure("Unable to resolve the legacy shared Downloads directory.")
        }

        return downloadsURL
            .appending(path: legacyStorageDirectoryName, directoryHint: .isDirectory)
    }

    static var storageDirectoryURL: URL {
        guard let applicationSupportURL: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            preconditionFailure("Unable to resolve the Application Support directory.")
        }

        return applicationSupportURL
            .appending(path: storageDirectoryName, directoryHint: .isDirectory)
    }

    static func defaultSourceColorHex(for index: Int) -> String {
        ["34C759", "0A84FF", "FF9500", "FF2D55", "AF52DE", "64D2FF"][index % 6]
    }
}
