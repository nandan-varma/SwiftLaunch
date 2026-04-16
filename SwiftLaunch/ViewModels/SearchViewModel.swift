import Combine
import Foundation

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published private(set) var sections: [SearchSection] = []
    @Published private(set) var selectedItem: SearchItem?

    private let manager = SearchManager()
    private var cancellables = Set<AnyCancellable>()

    enum MoveDirection {
        case up
        case down
    }

    init() {
        sections = manager.search(query: "")
        selectedItem = flatItems.first

        $query
            .debounce(for: .milliseconds(120), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.updateResults(for: query)
            }
            .store(in: &cancellables)
    }

    func moveSelection(direction: MoveDirection) {
        let items = flatItems
        guard !items.isEmpty else {
            selectedItem = nil
            return
        }

        let currentIndex = items.firstIndex { $0.id == selectedItem?.id } ?? -1
        let delta = direction == .down ? 1 : -1
        let nextIndex = min(max(currentIndex + delta, 0), items.count - 1)
        selectedItem = items[nextIndex]
    }

    func select(item: SearchItem) {
        selectedItem = item
    }

    private var flatItems: [SearchItem] {
        sections.flatMap { $0.items }
    }

    private func updateResults(for query: String) {
        let previousID = selectedItem?.id
        sections = manager.search(query: query)
        if let previousID {
            selectedItem = flatItems.first { $0.id == previousID } ?? flatItems.first
        } else {
            selectedItem = flatItems.first
        }
    }
}
