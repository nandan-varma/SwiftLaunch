import Foundation

final class SearchPipeline {
    private let providers: [SearchProvider]

    init(providers: [SearchProvider]) {
        self.providers = providers
    }

    func search(context: SearchContext) -> [SearchItem] {
        providers.flatMap { $0.search(context: context) }
    }
}
