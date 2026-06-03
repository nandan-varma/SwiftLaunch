import Foundation

final class ExtensionCatalogBuilder {
    private let extensionRegistry: ExtensionRegistry
    private let appManager: AppManager

    init(extensionRegistry: ExtensionRegistry, appManager: AppManager) {
        self.extensionRegistry = extensionRegistry
        self.appManager = appManager
    }

    func buildCatalog(query: String, windowCounts: [String: Int]) -> [ExtensionDescriptor] {
        let extensionDescriptors = extensionRegistry.extensions.map { bundle in
            ExtensionDescriptor(
                id: bundle.id,
                name: bundle.name,
                kind: .extensionBundle,
                entries: extensionEntries(for: bundle),
                children: []
            )
        }

        let applicationsDescriptor = applicationsDescriptor(query: query, windowCounts: windowCounts)

        return [applicationsDescriptor] + extensionDescriptors
    }

    private func extensionEntries(for bundle: ExtensionBundle) -> [ExtensionEntry] {
        let commandEntries = bundle.commands.map { command in
            ExtensionEntry(
                id: "cmd.\(bundle.id).\(command.id)",
                title: command.title,
                subtitle: command.subtitle,
                kind: .command,
                bundleIdentifier: nil,
                appURL: nil
            )
        }

        let quicklinkEntries = bundle.quicklinks.map { quicklink in
            ExtensionEntry(
                id: "quicklink.\(bundle.id).\(quicklink.id)",
                title: quicklink.title,
                subtitle: quicklink.subtitle ?? quicklink.url,
                kind: .quicklink,
                bundleIdentifier: nil,
                appURL: nil
            )
        }

        return commandEntries + quicklinkEntries
    }

    private func applicationsDescriptor(query: String, windowCounts: [String: Int]) -> ExtensionDescriptor {
        let apps = appManager.fetchApps(query: query, windowCounts: windowCounts)
        let entries = apps.map { app in
            ExtensionEntry(
                id: "app.\(app.bundleIdentifier)",
                title: app.name,
                subtitle: app.bundleIdentifier,
                kind: .application,
                bundleIdentifier: app.bundleIdentifier,
                appURL: app.url
            )
        }

        return ExtensionDescriptor(
            id: "applications",
            name: "Applications",
            kind: .group,
            entries: entries,
            children: []
        )
    }
}
