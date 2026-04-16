import Foundation

final class SearchManager {
    private let dataset: [SearchSection] = [
        SearchSection(
            id: "apps",
            title: "Apps",
            items: [
                SearchItem(id: "app.safari", title: "Safari", subtitle: "Application", kind: .app),
                SearchItem(id: "app.xcode", title: "Xcode", subtitle: "Developer Tools", kind: .app),
                SearchItem(id: "app.notes", title: "Notes", subtitle: "Productivity", kind: .app)
            ]
        ),
        SearchSection(
            id: "files",
            title: "Files",
            items: [
                SearchItem(id: "file.readme", title: "README.md", subtitle: "SwiftLaunch", kind: .file),
                SearchItem(id: "file.roadmap", title: "ROADMAP.md", subtitle: "SwiftLaunch", kind: .file),
                SearchItem(id: "file.design", title: "Design Notes.txt", subtitle: "Documents", kind: .file)
            ]
        ),
        SearchSection(
            id: "commands",
            title: "Commands",
            items: [
                SearchItem(id: "cmd.build", title: "Build App", subtitle: "Run build script", kind: .command),
                SearchItem(id: "cmd.open", title: "Open Settings", subtitle: "SwiftLaunch", kind: .command),
                SearchItem(id: "cmd.help", title: "Show Help", subtitle: "Documentation", kind: .command)
            ]
        )
    ]

    func search(query: String) -> [SearchSection] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return dataset }
        let lowercased = trimmed.lowercased()

        return dataset.compactMap { section in
            let filteredItems = section.items.filter { item in
                item.title.lowercased().contains(lowercased) || item.subtitle.lowercased().contains(lowercased)
            }
            guard !filteredItems.isEmpty else { return nil }
            return SearchSection(id: section.id, title: section.title, items: filteredItems)
        }
    }
}
