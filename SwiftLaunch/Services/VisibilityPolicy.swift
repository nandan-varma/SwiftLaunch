import Foundation

final class VisibilityPolicy {
    private let store: SettingsStore

    init(store: SettingsStore) {
        self.store = store
    }

    func isExtensionEnabled(_ bundleID: String) -> Bool {
        enabledValue(key: "ext.enabled.\(bundleID)")
    }

    func isCommandEnabled(bundleID: String, commandID: String) -> Bool {
        enabledValue(key: "cmd.enabled.\(bundleID).\(commandID)")
    }

    func isAppEnabled(bundleID: String) -> Bool {
        enabledValue(key: "app.enabled.\(bundleID)")
    }

    private func enabledValue(key: String) -> Bool {
        if !store.hasValue(forKey: key) {
            return true
        }
        return store.bool(forKey: key)
    }
}
