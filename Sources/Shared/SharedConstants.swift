import Foundation

enum SharedConstants {
    static let dashboardFileName: String = "dashboard_state.json"
    static let dashboardDidChangeNotificationName: String = "local.put.app.dashboardDidChange"
    static let downloadsLegacyStorageDirectoryName: String = "PUTSharedData"
    static let storageDirectoryName: String = "PUT"
    static let widgetKind: String = "PUTWidget"

    static var storageDirectoryURL: URL {
        guard let applicationSupportURL: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            preconditionFailure("Unable to resolve the Application Support directory.")
        }

        return applicationSupportURL.appending(path: storageDirectoryName, directoryHint: .isDirectory)
    }

    static var storageFileURL: URL {
        storageDirectoryURL.appending(path: dashboardFileName, directoryHint: .notDirectory)
    }

    static var downloadsLegacyFileURL: URL {
        guard let downloadsURL: URL = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first else {
            preconditionFailure("Unable to resolve the legacy shared Downloads directory.")
        }

        return downloadsURL
            .appending(path: downloadsLegacyStorageDirectoryName, directoryHint: .isDirectory)
            .appending(path: dashboardFileName, directoryHint: .notDirectory)
    }

    static func defaultSourceColorHex(for index: Int) -> String {
        ["34C759", "0A84FF", "FF9500", "FF2D55", "AF52DE", "64D2FF"][index % 6]
    }
}
