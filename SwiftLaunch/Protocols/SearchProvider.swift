import Foundation

typealias SearchProviderItem = SearchItem
typealias SearchProviderContext = SearchContext

protocol SearchProvider {
    func search(context: SearchProviderContext) -> [SearchProviderItem]
}
