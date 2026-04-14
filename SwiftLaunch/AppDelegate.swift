import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleHotkey),
            name: .hotkeyPressed,
            object: nil
        )
    }

    @objc private func handleHotkey() {
        if window == nil {
            createWindow()
        }

        if window?.isVisible == true {
            window?.orderOut(nil)
        } else {
            centerWindow()
            NSApp.activate(ignoringOtherApps: true)
            window?.makeKeyAndOrderFront(nil)
        }
    }

    private func createWindow() {
        let contentView = ContentView()
        let hostingView = NSHostingView(rootView: contentView)

        let visual = NSVisualEffectView()
        visual.material = .hudWindow
        visual.state = .active
        visual.blendingMode = .behindWindow

        let container = NSView()
        container.addSubview(visual)
        container.addSubview(hostingView)
        visual.translatesAutoresizingMaskIntoConstraints = false
        hostingView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            visual.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            visual.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            visual.topAnchor.constraint(equalTo: container.topAnchor),
            visual.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            hostingView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            hostingView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            hostingView.topAnchor.constraint(equalTo: container.topAnchor),
            hostingView.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 640, height: 420),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .statusBar
        window.hasShadow = true
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.contentView = container
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        self.window = window
    }

    private func centerWindow() {
        if let screen = NSScreen.main, let window = window {
            let frame = screen.visibleFrame
            let x = frame.midX - window.frame.size.width / 2
            let y = frame.midY - window.frame.size.height / 2
            window.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }
}

extension Notification.Name {
    static let hotkeyPressed = Notification.Name("SwiftLaunchHotkeyPressed")
}
