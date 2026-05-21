import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?
    private let hotkeyService = HotkeyService()
    private var clickOutsideMonitor: Any?
    private var escapeMonitor: Any?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleHotkey),
            name: Notification.Name("SwiftLaunchHotkeyPressed"),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleHotkeyPermissionRequired),
            name: Notification.Name("SwiftLaunchHotkeyPermissionRequired"),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWindowPermissionRequired),
            name: Notification.Name("SwiftLaunchWindowPermissionRequired"),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleHideWindow),
            name: Notification.Name("SwiftLaunchHideWindow"),
            object: nil
        )

        hotkeyService.start()

    }

    func applicationWillTerminate(_ notification: Notification) {
        hotkeyService.stop()
    }

    @objc private func handleHotkey() {
        if window == nil {
            createWindow()
        }

        if window?.isVisible == true {
            hideWindow()
        } else {
            showWindow()
        }
    }

    private func createWindow() {
        let contentView = ContentView()
        let hostingView = NSHostingView(rootView: contentView)

        let visual = NSVisualEffectView()
        visual.material = .popover
        visual.state = .active
        visual.blendingMode = .behindWindow

        let container = NSView()
        container.addSubview(visual)
        container.addSubview(hostingView)
        container.wantsLayer = true
        container.layer?.cornerRadius = 12
        container.layer?.masksToBounds = true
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

        let window = LauncherWindow(
            contentRect: NSRect(x: 0, y: 0, width: 680, height: 480),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .statusBar
        window.hasShadow = true
        if UserDefaults.standard.object(forKey: "showOnAllSpaces") == nil {
            UserDefaults.standard.set(true, forKey: "showOnAllSpaces")
        }
        if UserDefaults.standard.object(forKey: "centerOnShow") == nil {
            UserDefaults.standard.set(true, forKey: "centerOnShow")
        }
        let showOnAllSpaces = UserDefaults.standard.bool(forKey: "showOnAllSpaces")
        window.collectionBehavior = showOnAllSpaces ? [.canJoinAllSpaces, .fullScreenAuxiliary] : [.fullScreenAuxiliary]
        window.isReleasedWhenClosed = false
        window.isMovableByWindowBackground = true
        window.acceptsMouseMovedEvents = true
        window.ignoresMouseEvents = false
        window.contentView = container
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        self.window = window
    }

    @objc private func handleWindowPermissionRequired() {
        let alert = NSAlert()
        alert.messageText = "Enable Accessibility Access"
        alert.informativeText = "SwiftLaunch needs Accessibility permission to focus specific windows. Enable it in System Settings → Privacy & Security → Accessibility."
        alert.addButton(withTitle: "Open Settings")
        alert.addButton(withTitle: "Not Now")
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
        }
    }

    @objc private func handleHotkeyPermissionRequired() {
        let alert = NSAlert()
        alert.messageText = "Enable Accessibility Access"
        alert.informativeText = "SwiftLaunch needs Accessibility permission to listen for Option + Space. Enable it in System Settings → Privacy & Security → Accessibility."
        alert.addButton(withTitle: "Open Settings")
        alert.addButton(withTitle: "Not Now")
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
        }
    }

    private func showWindow() {
        guard let window = window else { return }
        let showOnAllSpaces = UserDefaults.standard.bool(forKey: "showOnAllSpaces")
        window.collectionBehavior = showOnAllSpaces ? [.canJoinAllSpaces, .fullScreenAuxiliary] : [.fullScreenAuxiliary]
        let centerOnShow = UserDefaults.standard.bool(forKey: "centerOnShow")
        if centerOnShow {
            centerWindow()
        }
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        NotificationCenter.default.post(name: Notification.Name("SwiftLaunchFocusSearch"), object: nil)
        startDismissMonitors()
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }

    @objc func openSettingsWindow() {
        hideWindow()
        if settingsWindow == nil {
            let hosting = NSHostingView(rootView: SettingsView())
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 560, height: 440),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = "SwiftLaunch Settings"
            window.center()
            window.isReleasedWhenClosed = false
            window.contentView = hosting
            window.toolbarStyle = .preference
            settingsWindow = window
        }

        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    private func hideWindow() {
        stopDismissMonitors()
        window?.orderOut(nil)
    }

    @objc private func handleHideWindow() {
        hideWindow()
    }

    private func startDismissMonitors() {
        stopDismissMonitors()

        clickOutsideMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] event in
            self?.handleClickOutside(event: event)
        }

        escapeMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            guard self.window?.isKeyWindow == true else { return event }
            guard event.keyCode == 53 else { return event }
            self.hideWindow()
            return nil
        }
    }

    private func stopDismissMonitors() {
        if let monitor = clickOutsideMonitor {
            NSEvent.removeMonitor(monitor)
            clickOutsideMonitor = nil
        }

        if let monitor = escapeMonitor {
            NSEvent.removeMonitor(monitor)
            escapeMonitor = nil
        }
    }

    private func handleClickOutside(event: NSEvent) {
        guard let window = window else { return }
        guard window.isVisible else { return }
        let clickPoint = NSEvent.mouseLocation
        if !window.frame.contains(clickPoint) {
            hideWindow()
        }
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

private final class LauncherWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
