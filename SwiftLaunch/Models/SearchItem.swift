import Foundation

struct SearchItem: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let kind: SearchItemKind
}

enum SearchItemKind: String, Hashable {
    case app
    case file
    case command
    case calculation
    case clipboard
}
