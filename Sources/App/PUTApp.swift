import AppKit
import SwiftUI

@main
struct PUTApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(width: 792, height: 356, alignment: .topLeading)
                .preferredColorScheme(.light)
                .onOpenURL { _ in
                    NSApp.activate(ignoringOtherApps: true)
                }
        }
        .defaultSize(width: 792, height: 356)
        .windowResizability(.contentSize)
        .windowStyle(.hiddenTitleBar)
    }
}
