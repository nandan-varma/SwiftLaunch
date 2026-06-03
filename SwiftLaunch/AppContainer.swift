import Foundation

final class AppContainer {
    static let shared = AppContainer()

    let settingsStore: SettingsStore
    let visibilityPolicy: VisibilityPolicy
    let searchPipeline: SearchPipeline
    let actionResolver: ActionResolver
    let catalogBuilder: ExtensionCatalogBuilder

    private init() {
        let store = UserDefaultsSettingsStore()
        self.settingsStore = store
        self.visibilityPolicy = VisibilityPolicy(store: store)

        let registry = ExtensionRegistry.shared
        self.searchPipeline = SearchPipeline(providers: [
            AppSearchProvider(appManager: AppManager.shared, visibility: visibilityPolicy),
            WindowSearchProvider(visibility: visibilityPolicy),
            ExtensionSearchProvider(registry: registry, visibility: visibilityPolicy)
        ])

        self.actionResolver = ActionResolver(registry: registry)
        self.catalogBuilder = ExtensionCatalogBuilder(
            extensionRegistry: registry,
            appManager: AppManager.shared
        )
    }
}
