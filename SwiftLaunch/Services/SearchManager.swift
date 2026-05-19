import Foundation

final class SearchManager {
    private let appManager = AppManager.shared
    private let windowManager = WindowManager.shared
    private let extensionRegistry = ExtensionRegistry.shared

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
                windowInfo: nil,
                extensionID: nil,
                commandID: nil,
                url: nil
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
                windowInfo: info,
                extensionID: nil,
                commandID: nil,
                url: nil
            )
        }

        let extensionItems = extensionRegistry.extensions.flatMap { bundle in
            let commandItems = bundle.commands.map { command in
                SearchItem(
                    id: "ext.\(bundle.id).\(command.id)",
                    title: command.title,
                    subtitle: command.subtitle ?? bundle.name,
                    kind: .command,
                    appInfo: nil,
                    windowInfo: nil,
                    extensionID: bundle.id,
                    commandID: command.id,
                    url: nil
                )
            }
            let quicklinkItems = bundle.quicklinks.map { quicklink in
                SearchItem(
                    id: "quicklink.\(bundle.id).\(quicklink.id)",
                    title: quicklink.title,
                    subtitle: quicklink.subtitle ?? "Quicklink",
                    kind: .quicklink,
                    appInfo: nil,
                    windowInfo: nil,
                    extensionID: bundle.id,
                    commandID: quicklink.id,
                    url: URL(string: quicklink.url)
                )
            }
            return commandItems + quicklinkItems
        }

        let filteredExtensionItems = filter(items: extensionItems, query: query)

        var sections: [SearchSection] = []
        if !filteredExtensionItems.isEmpty {
            sections.append(SearchSection(id: "commands", title: "Commands", items: filteredExtensionItems))
        }
        if !appItems.isEmpty {
            sections.append(SearchSection(id: "apps", title: "Apps", items: appItems))
        }
        if !windowItems.isEmpty {
            sections.append(SearchSection(id: "windows", title: "Windows", items: windowItems))
        }

        return sections
    }

    private func filter(items: [SearchItem], query: String) -> [SearchItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return items }
        let needle = trimmed.lowercased()
        return items.filter { item in
            item.title.lowercased().contains(needle) || item.subtitle.lowercased().contains(needle)
        }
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
