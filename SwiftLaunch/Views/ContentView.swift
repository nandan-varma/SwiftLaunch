import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("SwiftLaunch")
                .font(.system(size: 20, weight: .semibold))
            Text("Launcher UI scaffold")
                .foregroundColor(.secondary)
        }
        .frame(width: 640, height: 420)
        .padding(16)
    }
}
