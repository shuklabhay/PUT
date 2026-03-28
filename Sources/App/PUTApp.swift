import AppKit
import SwiftUI

@main
struct PUTApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 790, minHeight: 360)
                .onOpenURL { _ in
                    NSApp.activate(ignoringOtherApps: true)
                }
        }
        .windowResizability(.contentSize)
    }
}
