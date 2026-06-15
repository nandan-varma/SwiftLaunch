import AppKit
import Combine
import Foundation

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published private(set) var sections: [SearchSection] = []
    @Published private(set) var selectedItem: SearchItem?
    @Published private(set) var isKeyboardDriven: Bool = false

    private let manager: SearchManager
    private let actionResolver: ActionResolver
    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: AnyCancellable?

    enum MoveDirection {
        case up
        case down
    }

    init(container: AppContainer = .shared) {
        manager = SearchManager(
            appManager: AppManager.shared,
            windowManager: WindowManager.shared,
            pipeline: container.searchPipeline
        )
        actionResolver = container.actionResolver

        sections = manager.search(query: "")
        selectedItem = flatItems.first

        $query
            .debounce(for: .milliseconds(Constants.Search.debounceMilliseconds), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.updateResults(for: query)
            }
            .store(in: &cancellables)

        startRefreshTimer()
    }

    deinit {
        refreshTimer?.cancel()
    }

    private func startRefreshTimer() {
        refreshTimer = Timer.publish(every: Constants.Search.refreshIntervalSeconds, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.updateResults(for: self.query)
            }
    }

    func moveSelection(direction: MoveDirection) {
        let items = flatItems
        guard !items.isEmpty else {
            selectedItem = nil
            return
        }

        isKeyboardDriven = true
        let currentIndex = items.firstIndex { $0.id == selectedItem?.id } ?? -1
        let delta = direction == .down ? 1 : -1
        let nextIndex = min(max(currentIndex + delta, 0), items.count - 1)
        selectedItem = items[nextIndex]
    }

    func select(item: SearchItem) {
        selectedItem = item
    }

    func clearKeyboardDriven() {
        isKeyboardDriven = false
    }

    func activateSelected() {
        guard let selectedItem else { return }
        actionResolver.perform(item: selectedItem)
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
