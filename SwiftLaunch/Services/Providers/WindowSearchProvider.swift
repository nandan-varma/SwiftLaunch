import Foundation

final class WindowSearchProvider: SearchProvider {
    private let visibility: VisibilityPolicy

    init(visibility: VisibilityPolicy) {
        self.visibility = visibility
    }

    func search(context: SearchContext) -> [SearchItem] {
        context.windows.filter { visibility.isAppEnabled(bundleID: $0.bundleIdentifier) }.map { info in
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
    }
}
