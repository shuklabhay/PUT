import Darwin
import Foundation
import WidgetKit

struct SharedStore: @unchecked Sendable {
    static let shared: SharedStore = SharedStore()

    private let fileURL: URL
    private let legacyFileURL: URL

    init(
        fileURL: URL = SharedConstants.storageDirectoryURL.appending(path: SharedConstants.dashboardFileName),
        legacyFileURL: URL = SharedConstants.legacyStorageDirectoryURL.appending(path: SharedConstants.dashboardFileName),
    ) {
        self.fileURL = fileURL
        self.legacyFileURL = legacyFileURL
    }

    func load(persistInitialState: Bool = true, shouldReloadWidgetOnCreate: Bool = true) -> DashboardState {
        if !FileManager.default.fileExists(atPath: fileURL.path), let migratedState: DashboardState = migratedLegacyState() {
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
            try FileManager.default.createDirectory(at: SharedConstants.storageDirectoryURL, withIntermediateDirectories: true)
            try JSONEncoder().encode(nextState).write(to: fileURL, options: [.atomic])
            clearQuarantineAttribute(at: SharedConstants.storageDirectoryURL)
            clearQuarantineAttribute(at: fileURL)
            DistributedNotificationCenter.default().postNotificationName(
                Notification.Name(SharedConstants.dashboardDidChangeNotificationName),
                object: nil,
                userInfo: nil,
                options: [.deliverImmediately]
            )
            if shouldReloadWidget {
                WidgetCenter.shared.reloadTimelines(ofKind: SharedConstants.widgetKind)
                WidgetCenter.shared.reloadAllTimelines()
            }
            return nextState
        } catch {
            preconditionFailure("Unable to encode dashboard state: \(error.localizedDescription)")
        }
    }

    func reloadWidgetTimelines() -> Void {
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name(SharedConstants.dashboardDidChangeNotificationName),
            object: nil,
            userInfo: nil,
            options: [.deliverImmediately]
        )
        WidgetCenter.shared.reloadTimelines(ofKind: SharedConstants.widgetKind)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func migratedLegacyState() -> DashboardState? {
        guard
            FileManager.default.fileExists(atPath: legacyFileURL.path),
            let data: Data = try? Data(contentsOf: legacyFileURL),
            let state: DashboardState = try? JSONDecoder().decode(DashboardState.self, from: data)
        else {
            return nil
        }

        return state
    }

    private func clearQuarantineAttribute(at url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return
        }

        let result: Int32 = removexattr(url.path, "com.apple.quarantine", 0)
        if result == 0 || errno == ENOATTR || errno == EPERM {
            return
        }
    }
}
