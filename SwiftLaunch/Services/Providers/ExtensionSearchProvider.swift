import Foundation

final class ExtensionSearchProvider: SearchProvider {
    private let registry: ExtensionRegistry
    private let visibility: VisibilityPolicy

    init(registry: ExtensionRegistry, visibility: VisibilityPolicy) {
        self.registry = registry
        self.visibility = visibility
    }

    func search(context: SearchContext) -> [SearchItem] {
        let items = registry.extensions.flatMap { bundle -> [SearchItem] in
            guard visibility.isExtensionEnabled(bundle.id) else { return [] }
            let commandItems = bundle.commands.compactMap { command -> SearchItem? in
                guard visibility.isCommandEnabled(bundleID: bundle.id, commandID: command.id) else { return nil }
                return SearchItem(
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

            let quicklinkItems = bundle.quicklinks.compactMap { quicklink -> SearchItem? in
                guard visibility.isCommandEnabled(bundleID: bundle.id, commandID: quicklink.id) else { return nil }
                return SearchItem(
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

        return filter(items: items, query: context.query)
    }

    private func filter(items: [SearchItem], query: String) -> [SearchItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return items }
        let needle = trimmed.lowercased()
        return items.filter { item in
            item.title.lowercased().contains(needle) || item.subtitle.lowercased().contains(needle)
        }
    }
}
