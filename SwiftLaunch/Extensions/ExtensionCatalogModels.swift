import Foundation

struct ExtensionDescriptor: Identifiable, Hashable {
    let id: String
    let name: String
    let kind: ExtensionDescriptorKind
    let entries: [ExtensionEntry]
    let children: [ExtensionDescriptor]

    func with(entries: [ExtensionEntry], children: [ExtensionDescriptor] = []) -> ExtensionDescriptor {
        ExtensionDescriptor(id: id, name: name, kind: kind, entries: entries, children: children)
    } 
}

enum ExtensionDescriptorKind: String, Hashable {
    case extensionBundle
    case group
}

struct ExtensionEntry: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String?
    let kind: ExtensionEntryKind
    let bundleIdentifier: String?
    let appURL: URL?
}

enum ExtensionEntryKind: String, Hashable {
    case command
    case quicklink
    case application
}
