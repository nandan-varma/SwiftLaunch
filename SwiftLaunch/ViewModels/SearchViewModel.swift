import AppKit
import Combine
import Foundation

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published private(set) var sections: [SearchSection] = []
    @Published private(set) var selectedItem: SearchItem?
    /// True when the last selection change came from keyboard navigation
    @Published private(set) var isKeyboardDriven: Bool = false

    private let manager = SearchManager()
    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: AnyCancellable?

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

        refreshTimer = Timer.publish(every: 2.5, on: .main, in: .common)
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
        switch selectedItem.kind {
        case .app:
            if let appInfo = selectedItem.appInfo {
                if appInfo.isRunning {
                    if let app = NSRunningApplication.runningApplications(withBundleIdentifier: appInfo.bundleIdentifier).first {
                        app.activate(options: [NSApplication.ActivationOptions.activateAllWindows, NSApplication.ActivationOptions.activateIgnoringOtherApps])
                    }
                } else {
                    NSWorkspace.shared.openApplication(at: appInfo.url, configuration: NSWorkspace.OpenConfiguration())
                }
            }
        case .window:
            if let windowInfo = selectedItem.windowInfo {
                WindowManager.shared.activateWindow(windowInfo)
            }
        case .command:
            activateExtensionCommand(selectedItem)
        case .quicklink:
            if let url = selectedItem.url {
                NSWorkspace.shared.open(url)
            }
        default:
            break
        }
    }

    private func activateExtensionCommand(_ item: SearchItem) {
        guard let extensionID = item.extensionID, let commandID = item.commandID else { return }
        let registry = ExtensionRegistry.shared
        guard let bundle = registry.extensions.first(where: { $0.id == extensionID }) else { return }
        guard let command = bundle.commands.first(where: { $0.id == commandID }) else { return }
        guard let action = command.action else { return }
        switch action.type {
        case .openSettings:
            DispatchQueue.main.async {
                NSApp.sendAction(#selector(AppDelegate.openSettingsWindow), to: nil, from: nil)
            }
        case .openURL:
            let url = URL(string: action.value)
            if let url {
                NSWorkspace.shared.open(url)
            }
        }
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
