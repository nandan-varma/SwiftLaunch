import XCTest
@testable import SwiftLaunch

final class SearchPipelineTests: XCTestCase {
    func testEmptyQueryReturnsResults() {
        let pipeline = SearchPipeline(providers: [])
        let context = SearchContext(query: "", windows: [], windowCounts: [:])
        let results = pipeline.search(context: context)
        XCTAssertTrue(results.isEmpty)
    }

    func testPipelineComposesResults() {
        let mockProvider = MockSearchProvider(results: [
            SearchItem(
                id: "test.1",
                title: "Test App",
                subtitle: "Test Subtitle",
                kind: .app,
                appInfo: nil,
                windowInfo: nil,
                extensionID: nil,
                commandID: nil,
                url: nil
            )
        ])
        let pipeline = SearchPipeline(providers: [mockProvider])
        let context = SearchContext(query: "test", windows: [], windowCounts: [:])
        let results = pipeline.search(context: context)
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.title, "Test App")
    }
}

final class VisibilityPolicyTests: XCTestCase {
    func testDefaultEnabledWhenNoValue() {
        let store = MockSettingsStore()
        let policy = VisibilityPolicy(store: store)
        let result = policy.isExtensionEnabled("com.test.extension")
        XCTAssertTrue(result)
    }

    func testRespectsStoredValue() {
        let store = MockSettingsStore()
        store.set(false, forKey: "ext.enabled.com.test.extension")
        let policy = VisibilityPolicy(store: store)
        let result = policy.isExtensionEnabled("com.test.extension")
        XCTAssertFalse(result)
    }
}

final class ConstantsTests: XCTestCase {
    func testWindowDimensionsArePositive() {
        XCTAssertGreaterThan(Constants.Window.width, 0)
        XCTAssertGreaterThan(Constants.Window.height, 0)
    }

    func testSearchDebounceIsReasonable() {
        XCTAssertGreaterThan(Constants.Search.debounceMilliseconds, 0)
        XCTAssertLessThan(Constants.Search.debounceMilliseconds, 1000)
    }

    func testUserDefaultsKeyPrefixes() {
        let extKey = Constants.UserDefaultsKeys.extensionEnabled("com.test")
        XCTAssertTrue(extKey.hasPrefix("ext.enabled."))

        let cmdKey = Constants.UserDefaultsKeys.commandEnabled("com.test", "cmd1")
        XCTAssertTrue(cmdKey.hasPrefix("cmd.enabled."))

        let appKey = Constants.UserDefaultsKeys.appEnabled("com.test")
        XCTAssertTrue(appKey.hasPrefix("app.enabled."))
    }
}

final class MockSearchProvider: SearchProvider {
    private let results: [SearchItem]

    init(results: [SearchItem]) {
        self.results = results
    }

    func search(context: SearchProviderContext) -> [SearchProviderItem] {
        results
    }
}

final class MockSettingsStore: SettingsStore {
    private var storage: [String: Bool] = [:]
    private var hasValueSet: Set<String> = []

    func bool(forKey key: String) -> Bool {
        storage[key] ?? false
    }

    func set(_ value: Bool, forKey key: String) {
        storage[key] = value
        hasValueSet.insert(key)
    }

    func hasValue(forKey key: String) -> Bool {
        hasValueSet.contains(key)
    }
}
