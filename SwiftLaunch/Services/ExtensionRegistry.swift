import Foundation

final class ExtensionRegistry {
    static let shared = ExtensionRegistry()

    private(set) var extensions: [ExtensionBundle] = []

    private init() {
        loadDefaults()
    }

    func loadDefaults() {
        extensions = DefaultExtensions.bundles
    }
}
