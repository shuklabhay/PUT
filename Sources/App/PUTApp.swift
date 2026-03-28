import AppKit
import SwiftUI

@main
struct PUTApp: App {
    init() {
        SharedStore.shared.reloadWidgetTimelines()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(width: 792, height: 420, alignment: .topLeading)
                .preferredColorScheme(.light)
                .onOpenURL { _ in
                    NSApp.activate(ignoringOtherApps: true)
                    SharedStore.shared.reloadWidgetTimelines()
                }
        }
        .defaultSize(width: 792, height: 420)
        .windowResizability(.contentSize)
        .windowStyle(.hiddenTitleBar)
    }
}
