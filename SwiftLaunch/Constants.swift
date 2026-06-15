import Foundation

enum Constants {
    enum Window {
        static let width: CGFloat = 680
        static let height: CGFloat = 480
    }

    enum Settings {
        static let width: CGFloat = 640
        static let height: CGFloat = 480
    }

    enum Search {
        static let debounceMilliseconds: Int = 120
        static let refreshIntervalSeconds: Double = 2.5
        static let maxResults: Int = 40
    }

    enum Hotkey {
        static let keyCode: UInt16 = 49
        static let defaultLabel: String = "Option + Space"
    }

    enum UserDefaultsKeys {
        static let closeAfterAction = "closeAfterAction"
        static let showOnAllSpaces = "showOnAllSpaces"
        static let centerOnShow = "centerOnShow"
        static let startAtLogin = "startAtLogin"
        static let hotkeyLabel = "hotkeyLabel"

        static func extensionEnabled(_ bundleID: String) -> String {
            "ext.enabled.\(bundleID)"
        }

        static func commandEnabled(_ bundleID: String, _ commandID: String) -> String {
            "cmd.enabled.\(bundleID).\(commandID)"
        }

        static func appEnabled(_ bundleID: String) -> String {
            "app.enabled.\(bundleID)"
        }
    }

    enum Notifications {
        static let hotkeyPressed = Notification.Name("SwiftLaunchHotkeyPressed")
        static let hotkeyPermissionRequired = Notification.Name("SwiftLaunchHotkeyPermissionRequired")
        static let windowPermissionRequired = Notification.Name("SwiftLaunchWindowPermissionRequired")
        static let hideWindow = Notification.Name("SwiftLaunchHideWindow")
        static let focusSearch = Notification.Name("SwiftLaunchFocusSearch")
    }
}
