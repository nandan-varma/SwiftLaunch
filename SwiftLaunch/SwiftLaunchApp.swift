import SwiftUI

@main
struct SwiftLaunchApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            Text("SwiftLaunch Settings")
                .frame(width: 420, height: 240)
        }
    }
}
