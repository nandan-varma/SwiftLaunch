import SwiftUI

struct ResultsListView: View {
    let sections: [SearchSection]
    let selectedID: String?
    let onSelect: (SearchItem) -> Void

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    ForEach(sections) { section in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(section.title)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)

                            ForEach(section.items) { item in
                                ResultRow(item: item, isSelected: item.id == selectedID) {
                                    onSelect(item)
                                }
                                .id(item.id)
                            }
                        }
                    }
                }
                .padding(.vertical, 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onChange(of: selectedID) { value in
                guard let value else { return }
                withAnimation(.easeInOut(duration: 0.12)) {
                    proxy.scrollTo(value, anchor: .center)
                }
            }
        }
    }
}

private struct ResultRow: View {
    let item: SearchItem
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(colorForKind(item.kind))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(item.title)
                        .font(.system(size: 14, weight: .medium))
                    if item.kind == .app, let appInfo = item.appInfo, appInfo.isRunning {
                        Circle()
                            .fill(Color.green.opacity(0.85))
                            .frame(width: 6, height: 6)
                    }
                }
                Text(item.subtitle)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isSelected {
                ShortcutGlyph(text: "↩")
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? Color.white.opacity(0.2) : Color.clear)
        )
        .contentShape(RoundedRectangle(cornerRadius: 10))
        .onHover { hovering in
            if hovering {
                onSelect()
            }
        }
        .onTapGesture {
            onSelect()
        }
    }

    private func colorForKind(_ kind: SearchItemKind) -> Color {
        switch kind {
        case .app:
            return Color.green.opacity(0.85)
        case .file:
            return Color.blue.opacity(0.85)
        case .command:
            return Color.orange.opacity(0.85)
        case .calculation:
            return Color.teal.opacity(0.85)
        case .clipboard:
            return Color.pink.opacity(0.85)
        case .window:
            return Color.purple.opacity(0.75)
        }
    }
}

private struct ShortcutGlyph: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .padding(.vertical, 3)
            .padding(.horizontal, 6)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(0.18))
            )
    }
}
