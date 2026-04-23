import Foundation

final class SearchManager {
    private let appManager = AppManager.shared
    private let windowManager = WindowManager.shared

    func search(query: String) -> [SearchSection] {
        let windows = windowManager.fetchWindows(query: query)
        let windowCounts = Dictionary(grouping: windows, by: { $0.bundleIdentifier })
            .mapValues { $0.count }

        let apps = appManager.fetchApps(query: query, windowCounts: windowCounts)

        let appItems = apps.map { info in
            SearchItem(
                id: "app.\(info.bundleIdentifier)",
                title: info.name,
                subtitle: appSubtitle(info),
                kind: .app,
                appInfo: info,
                windowInfo: nil
            )
        }

        let windowItems = windows.map { info in
            let title = info.title.isEmpty ? info.appName : "\(info.appName) — \(info.title)"
            return SearchItem(
                id: "window.\(info.windowID)",
                title: title,
                subtitle: "Window",
                kind: .window,
                appInfo: nil,
                windowInfo: info
            )
        }

        var sections: [SearchSection] = []
        if !appItems.isEmpty {
            sections.append(SearchSection(id: "apps", title: "Apps", items: appItems))
        }
        if !windowItems.isEmpty {
            sections.append(SearchSection(id: "windows", title: "Windows", items: windowItems))
        }

        return sections
    }

    private func appSubtitle(_ info: AppInfo) -> String {
        if info.isRunning {
            if info.windowCount > 0 {
                let label = info.windowCount == 1 ? "window" : "windows"
                return "Running · \(info.windowCount) \(label)"
            }
            return "Running"
        }
        return "Application"
    }
}
