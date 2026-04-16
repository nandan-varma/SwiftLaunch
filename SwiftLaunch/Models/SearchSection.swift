import Foundation

struct SearchSection: Identifiable, Hashable {
    let id: String
    let title: String
    var items: [SearchItem]
}
