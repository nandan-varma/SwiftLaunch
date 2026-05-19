import Foundation

enum DefaultExtensions {
    static let bundles: [ExtensionBundle] = [
        ExtensionBundle(
            id: "core.commands",
            name: "Core Commands",
            version: "1.0.0",
            author: "SwiftLaunch",
            icon: nil,
            commands: [
                ExtensionCommand(
                    id: "open-settings",
                    title: "Open Settings",
                    subtitle: "Preferences",
                    kind: .command,
                    action: ExtensionAction(type: .openSettings, value: "")
                )
            ],
            quicklinks: []
        ),
        ExtensionBundle(
            id: "core.quicklinks",
            name: "Quicklinks",
            version: "1.0.0",
            author: "SwiftLaunch",
            icon: nil,
            commands: [],
            quicklinks: [
                ExtensionQuicklink(
                    id: "swift-launch",
                    title: "SwiftLaunch",
                    subtitle: "Open project website",
                    url: "https://example.com"
                ),
                ExtensionQuicklink(
                    id: "docs",
                    title: "Documentation",
                    subtitle: "Open docs",
                    url: "https://example.com/docs"
                )
            ]
        )
    ]
}
