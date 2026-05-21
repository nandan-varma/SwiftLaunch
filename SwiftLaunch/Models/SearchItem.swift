import Foundation

struct SearchItem: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let kind: SearchItemKind
    let appInfo: AppInfo?
    let windowInfo: WindowInfo?
    let extensionID: String?
    let commandID: String?
    let url: URL?
}

enum SearchItemKind: String, Hashable {
    case app
    case file
    case command
    case calculation
    case clipboard
    case window
    case quicklink
    case extensionGroup
}

struct AppInfo: Hashable {
    let bundleIdentifier: String
    let name: String
    let url: URL
    let isRunning: Bool
    let windowCount: Int
}

struct WindowInfo: Hashable {
    let windowID: String
    let title: String
    let appName: String
    let bundleIdentifier: String
    let processIdentifier: pid_t
}
