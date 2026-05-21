import Foundation

final class AppSearchProvider: SearchProvider {
    private let appManager: AppManager
    private let visibility: VisibilityPolicy

    init(appManager: AppManager, visibility: VisibilityPolicy) {
        self.appManager = appManager
        self.visibility = visibility
    }

    func search(context: SearchContext) -> [SearchItem] {
        let apps = appManager.fetchApps(query: context.query, windowCounts: context.windowCounts)
        return apps.filter { visibility.isAppEnabled(bundleID: $0.bundleIdentifier) }.map { info in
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
