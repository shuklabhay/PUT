import Foundation
import WidgetKit

struct SharedStore: @unchecked Sendable {
    static let shared: SharedStore = SharedStore()

    private let fileURL: URL

    init(fileURL: URL = SharedConstants.storageDirectoryURL.appending(path: SharedConstants.dashboardFileName)) {
        self.fileURL = fileURL
    }

    func load() -> DashboardState {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            let initial: DashboardState = DashboardState.initial
            save(initial)
            return initial
        }

        do {
            return try JSONDecoder().decode(DashboardState.self, from: Data(contentsOf: fileURL))
        } catch {
            preconditionFailure("Unable to decode dashboard state: \(error.localizedDescription)")
        }
    }

    @discardableResult
    func save(_ state: DashboardState) -> DashboardState {
        var nextState: DashboardState = state
        nextState.updatedAt = Date()

        do {
            try FileManager.default.createDirectory(at: SharedConstants.storageDirectoryURL, withIntermediateDirectories: true)
            try JSONEncoder().encode(nextState).write(to: fileURL, options: [.atomic])
            WidgetCenter.shared.reloadTimelines(ofKind: SharedConstants.widgetKind)
            return nextState
        } catch {
            preconditionFailure("Unable to encode dashboard state: \(error.localizedDescription)")
        }
    }
}
