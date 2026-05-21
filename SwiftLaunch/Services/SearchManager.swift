import Foundation

final class SearchManager {
    private let appManager: AppManager
    private let windowManager: WindowManager
    private let pipeline: SearchPipeline

    init(appManager: AppManager, windowManager: WindowManager, pipeline: SearchPipeline) {
        self.appManager = appManager
        self.windowManager = windowManager
        self.pipeline = pipeline
    }

    func search(query: String) -> [SearchSection] {
        let windows = windowManager.fetchWindows(query: query)
        let windowCounts = Dictionary(grouping: windows, by: { $0.bundleIdentifier })
            .mapValues { $0.count }

        let context = SearchContext(query: query, windows: windows, windowCounts: windowCounts)
        let items = pipeline.search(context: context)

        let commandItems = items.filter { $0.kind == .command || $0.kind == .quicklink }
        let appItems = items.filter { $0.kind == .app }
        let windowItems = items.filter { $0.kind == .window }

        var sections: [SearchSection] = []
        if !commandItems.isEmpty {
            sections.append(SearchSection(id: "commands", title: "Commands", items: commandItems))
        }
        if !appItems.isEmpty {
            sections.append(SearchSection(id: "apps", title: "Apps", items: appItems))
        }
        if !windowItems.isEmpty {
            sections.append(SearchSection(id: "windows", title: "Windows", items: windowItems))
        }

        return sections
    }
}
