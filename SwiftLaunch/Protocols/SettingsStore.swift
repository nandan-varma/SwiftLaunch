import Foundation

protocol SettingsStore {
    func bool(forKey key: String) -> Bool
    func set(_ value: Bool, forKey key: String)
    func hasValue(forKey key: String) -> Bool
}

final class UserDefaultsSettingsStore: SettingsStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func bool(forKey key: String) -> Bool {
        defaults.bool(forKey: key)
    }

    func set(_ value: Bool, forKey key: String) {
        defaults.set(value, forKey: key)
    }

    func hasValue(forKey key: String) -> Bool {
        defaults.object(forKey: key) != nil
    }
}
