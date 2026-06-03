import Foundation

struct ExtensionBundle: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let version: String
    let author: String?
    let icon: String?
    let commands: [ExtensionCommand]
    let quicklinks: [ExtensionQuicklink]
}

struct ExtensionCommand: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let subtitle: String?
    let kind: ExtensionCommandKind
    let action: ExtensionAction?
}

enum ExtensionCommandKind: String, Codable, Hashable {
    case command
    case quicklink
}

struct ExtensionQuicklink: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let subtitle: String?
    let url: String
}

struct ExtensionAction: Hashable, Codable {
    let type: ExtensionActionType
    let value: String
}

enum ExtensionActionType: String, Codable, Hashable {
    case openURL
    case openSettings
}
