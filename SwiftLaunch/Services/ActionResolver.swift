import AppKit
import Foundation

final class ActionResolver {
    private let registry: ExtensionRegistry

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
        default:
            break
        }
    }

    private func activateApp(_ item: SearchItem) {
        guard let appInfo = item.appInfo else { return }
        if appInfo.isRunning {
            if let app = NSRunningApplication.runningApplications(withBundleIdentifier: appInfo.bundleIdentifier).first {
                app.activate(options: [NSApplication.ActivationOptions.activateAllWindows, NSApplication.ActivationOptions.activateIgnoringOtherApps])
            }
        } else {
            NSWorkspace.shared.openApplication(at: appInfo.url, configuration: NSWorkspace.OpenConfiguration())
        }
    }

    private func activateWindow(_ item: SearchItem) {
        guard let windowInfo = item.windowInfo else { return }
        WindowManager.shared.activateWindow(windowInfo)
    }

    private func activateExtensionCommand(_ item: SearchItem) {
        guard let extensionID = item.extensionID, let commandID = item.commandID else { return }
        guard let bundle = registry.extensions.first(where: { $0.id == extensionID }) else { return }
        guard let command = bundle.commands.first(where: { $0.id == commandID }) else { return }
        guard let action = command.action else { return }
        switch action.type {
        case .openSettings:
            DispatchQueue.main.async {
                NSApp.sendAction(#selector(AppDelegate.openSettingsWindow), to: nil, from: nil)
            }
        case .openURL:
            if let url = URL(string: action.value) {
                NSWorkspace.shared.open(url)
            }
        }
    }

    private func openQuicklink(_ item: SearchItem) {
        if let url = item.url {
            NSWorkspace.shared.open(url)
        }
    }
}
