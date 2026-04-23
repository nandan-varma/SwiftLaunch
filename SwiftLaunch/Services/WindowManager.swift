import AppKit
import ApplicationServices

final class WindowManager {
    static let shared = WindowManager()

    func fetchWindows(query: String) -> [WindowInfo] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let lowercased = trimmed.lowercased()

        let windowInfoList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        var windows: [WindowInfo] = []

        for info in windowInfoList {
            guard let ownerPID = info[kCGWindowOwnerPID as String] as? pid_t else { continue }
            guard let ownerName = info[kCGWindowOwnerName as String] as? String else { continue }
            let windowName = (info[kCGWindowName as String] as? String) ?? ""
            let windowNumber = (info[kCGWindowNumber as String] as? Int) ?? 0

            guard let app = NSRunningApplication(processIdentifier: ownerPID), app.activationPolicy == .regular else { continue }
            let bundleIdentifier = app.bundleIdentifier ?? ""

            let matchTarget = "\(ownerName) \(windowName)".lowercased()
            if !lowercased.isEmpty && !matchTarget.contains(lowercased) {
                continue
            }

            windows.append(
                WindowInfo(
                    windowID: "\(windowNumber)",
                    title: windowName,
                    appName: ownerName,
                    bundleIdentifier: bundleIdentifier,
                    processIdentifier: ownerPID
                )
            )
        }

        return windows
    }

    func activateWindow(_ info: WindowInfo) {
        guard ensureAccessibilityPermissions() else {
            NotificationCenter.default.post(name: .windowPermissionRequired, object: nil)
            return
        }

        guard let app = NSRunningApplication(processIdentifier: info.processIdentifier) else { return }
        app.activate(options: [NSApplication.ActivationOptions.activateAllWindows, NSApplication.ActivationOptions.activateIgnoringOtherApps])

        let appElement = AXUIElementCreateApplication(info.processIdentifier)
        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(appElement, kAXWindowsAttribute as CFString, &value)
        guard result == .success, let windowElements = value as? [AXUIElement] else { return }

        let targetWindow: AXUIElement?
        if info.title.isEmpty {
            targetWindow = windowElements.first
        } else {
            targetWindow = windowElements.first { windowTitle($0) == info.title }
        }

        if let targetWindow {
            AXUIElementSetAttributeValue(targetWindow, kAXMainAttribute as CFString, kCFBooleanTrue)
            AXUIElementSetAttributeValue(targetWindow, kAXFocusedAttribute as CFString, kCFBooleanTrue)
            AXUIElementPerformAction(targetWindow, kAXRaiseAction as CFString)
        }
    }

    private func ensureAccessibilityPermissions() -> Bool {
        if AXIsProcessTrusted() {
            return true
        }

        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    private func windowTitle(_ element: AXUIElement) -> String {
        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(element, kAXTitleAttribute as CFString, &value)
        guard result == .success else { return "" }
        return (value as? String) ?? ""
    }
}

extension Notification.Name {
    static let windowPermissionRequired = Notification.Name("SwiftLaunchWindowPermissionRequired")
}
