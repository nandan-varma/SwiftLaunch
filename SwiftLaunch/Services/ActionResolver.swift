import AppKit
import Foundation
import os.log

final class ActionResolver {
    private let registry: ExtensionRegistry
    private let logger = Logger(subsystem: "com.nandanvarma.SwiftLaunch", category: "ActionResolver")

    init(registry: ExtensionRegistry) {
        self.registry = registry
    }

    func perform(item: SearchItem) {
        switch item.kind {
        case .app:
            activateApp(item)
        case .window:
            activateWindow(item)
        case .command:
            activateExtensionCommand(item)
        case .quicklink:
            openQuicklink(item)
        case .file, .calculation, .clipboard, .extensionGroup:
            logger.warning("Unhandled SearchItemKind: \(item.kind.rawValue)")
        }
    }

    private func activateApp(_ item: SearchItem) {
        guard let appInfo = item.appInfo else {
            logger.error("Missing appInfo for app item: \(item.id)")
            return
        }
        if appInfo.isRunning {
            if let app = NSRunningApplication.runningApplications(withBundleIdentifier: appInfo.bundleIdentifier).first {
                app.activate(options: [NSApplication.ActivationOptions.activateAllWindows, NSApplication.ActivationOptions.activateIgnoringOtherApps])
            }
        } else {
            NSWorkspace.shared.openApplication(at: appInfo.url, configuration: NSWorkspace.OpenConfiguration())
        }
    }

    private func activateWindow(_ item: SearchItem) {
        guard let windowInfo = item.windowInfo else {
            logger.error("Missing windowInfo for window item: \(item.id)")
            return
        }
        WindowManager.shared.activateWindow(windowInfo)
    }

    private func activateExtensionCommand(_ item: SearchItem) {
        guard let extensionID = item.extensionID, let commandID = item.commandID else {
            logger.error("Missing extensionID or commandID for command item: \(item.id)")
            return
        }
        guard let bundle = registry.extensions.first(where: { $0.id == extensionID }) else {
            logger.error("Extension not found: \(extensionID)")
            return
        }
        guard let command = bundle.commands.first(where: { $0.id == commandID }) else {
            logger.error("Command not found: \(commandID) in extension: \(extensionID)")
            return
        }
        guard let action = command.action else {
            logger.error("No action defined for command: \(commandID)")
            return
        }
        switch action.type {
        case .openSettings:
            DispatchQueue.main.async {
                NSApp.sendAction(#selector(AppDelegate.openSettingsWindow), to: nil, from: nil)
            }
        case .openURL:
            guard let url = URL(string: action.value), url.scheme != nil else {
                logger.error("Invalid URL: \(action.value)")
                return
            }
            NSWorkspace.shared.open(url)
        }
    }

    private func openQuicklink(_ item: SearchItem) {
        guard let url = item.url else {
            logger.error("Missing URL for quicklink item: \(item.id)")
            return
        }
        guard url.scheme != nil else {
            logger.error("Invalid quicklink URL: \(url.absoluteString)")
            return
        }
        NSWorkspace.shared.open(url)
    }
}
