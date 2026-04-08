import Foundation
import WidgetKit

struct SharedStore: @unchecked Sendable {
    static let shared: SharedStore = SharedStore()

    private let fileURL: URL
    private let legacyFileURLs: [URL]
    private let storageDirectoryURL: URL

    init(
        fileURL: URL = SharedConstants.storageFileURL,
        legacyFileURLs: [URL] = [
            SharedConstants.applicationSupportLegacyFileURL,
            SharedConstants.downloadsLegacyFileURL,
        ],
        storageDirectoryURL: URL = SharedConstants.storageDirectoryURL,
    ) {
        self.fileURL = fileURL
        self.legacyFileURLs = legacyFileURLs
        self.storageDirectoryURL = storageDirectoryURL
    }

    func load(persistInitialState: Bool = true, shouldReloadWidgetOnCreate: Bool = true) -> DashboardState {
        if !FileManager.default.fileExists(atPath: fileURL.path), let migratedState: DashboardState = migratedLegacyState() {
            guard persistInitialState else {
                return migratedState
            }
            return save(migratedState, shouldReloadWidget: shouldReloadWidgetOnCreate)
        }

        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            let initial: DashboardState = DashboardState.initial
            if persistInitialState {
                _ = save(initial, shouldReloadWidget: shouldReloadWidgetOnCreate)
            }
            return initial
        }

        guard
            let data: Data = try? Data(contentsOf: fileURL),
            let state: DashboardState = try? JSONDecoder().decode(DashboardState.self, from: data)
        else {
            let initial: DashboardState = DashboardState.initial
            if persistInitialState {
                _ = save(initial, shouldReloadWidget: shouldReloadWidgetOnCreate)
            }
            return initial
        }

        return state
    }

    @discardableResult
    func save(_ state: DashboardState, shouldReloadWidget: Bool = true) -> DashboardState {
        var nextState: DashboardState = state
        nextState.updatedAt = Date()

        do {
            try FileManager.default.createDirectory(at: storageDirectoryURL, withIntermediateDirectories: true)
            try JSONEncoder().encode(nextState).write(to: fileURL, options: [.atomic])
            DistributedNotificationCenter.default().postNotificationName(
                Notification.Name(SharedConstants.dashboardDidChangeNotificationName),
                object: nil,
                userInfo: nil,
                options: [.deliverImmediately]
            )
            if shouldReloadWidget {
                WidgetCenter.shared.reloadTimelines(ofKind: SharedConstants.widgetKind)
            }
            return nextState
        } catch {
            preconditionFailure("Unable to encode dashboard state: \(error.localizedDescription)")
        }
    }

    private func migratedLegacyState() -> DashboardState? {
        for legacyFileURL in legacyFileURLs where FileManager.default.fileExists(atPath: legacyFileURL.path) {
            guard
                let data: Data = try? Data(contentsOf: legacyFileURL),
                let state: DashboardState = try? JSONDecoder().decode(DashboardState.self, from: data)
            else {
                continue
            }

            return state
        }

        return nil
    }
}
