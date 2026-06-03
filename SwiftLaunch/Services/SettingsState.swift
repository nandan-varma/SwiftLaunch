import Foundation
import SwiftUI

@MainActor
final class SettingsState: ObservableObject {
    @Published private var values: [String: Bool] = [:]

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func binding(for key: String, defaultValue: Bool = true) -> Binding<Bool> {
        if values[key] == nil {
            let initialValue = defaults.object(forKey: key) == nil ? defaultValue : defaults.bool(forKey: key)
            values[key] = initialValue
        }

        return Binding(
            get: { [weak self] in
                self?.values[key] ?? defaultValue
            },
            set: { [weak self] newValue in
                self?.values[key] = newValue
                self?.defaults.set(newValue, forKey: key)
            }
        )
    }
}
