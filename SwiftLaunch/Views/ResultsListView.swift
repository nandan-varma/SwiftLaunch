import SwiftUI
import AppKit

struct ResultsListView: View {
    let sections: [SearchSection]
    let selectedID: String?
    let isKeyboardDriven: Bool
    let onSelect: (SearchItem) -> Void
    let onMouseMoved: () -> Void

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(sections) { section in
                        // Section header
                        Text(section.title)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .padding(.horizontal, 16)
                            .padding(.top, sections.first?.id == section.id ? 6 : 14)
                            .padding(.bottom, 4)

                        ForEach(section.items) { item in
                            ResultRow(item: item, isSelected: item.id == selectedID, isKeyboardDriven: isKeyboardDriven) {
                                onSelect(item)
                            } onMouseMoved: {
                                onMouseMoved()
                            }
                            .id(item.id)
                        }
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onChange(of: selectedID) { value in
                guard let value else { return }
                // Only auto-scroll when selection was driven by keyboard
                if isKeyboardDriven {
                    withAnimation(.easeInOut(duration: 0.1)) {
                        proxy.scrollTo(value, anchor: .center)
                    }
                }
            }
        }
    }
}

private struct ResultRow: View {
    let item: SearchItem
    let isSelected: Bool
    let isKeyboardDriven: Bool
    let onSelect: () -> Void
    let onMouseMoved: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            // App icon or SF Symbol
            Group {
                if item.kind == .app, let appInfo = item.appInfo {
                    AppIconView(url: appInfo.url)
                } else if item.kind == .window, let windowInfo = item.windowInfo {
                    WindowAppIconView(bundleIdentifier: windowInfo.bundleIdentifier)
                } else {
                    Image(systemName: iconName(for: item.kind))
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                        .frame(width: 28, height: 28)
                }
            }
            .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(item.title)
                        .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    if item.kind == .app, let appInfo = item.appInfo, appInfo.isRunning {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 5, height: 5)
                    }
                }

                Text(item.subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if isSelected {
                Text("↩")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.15))
                    )
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isSelected ? Color.accentColor : Color.clear)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.08), value: isSelected)
        .onHover { hovering in
            // Only select on hover when the mouse is actually moving (not keyboard-driven scroll)
            if hovering && !isKeyboardDriven {
                onSelect()
            }
        }
        .onTapGesture {
            onMouseMoved()
            onSelect()
        }
    }

    private func iconName(for kind: SearchItemKind) -> String {
        switch kind {
        case .app:
            return "app.fill"
        case .file:
            return "doc.fill"
        case .command:
            return "terminal.fill"
        case .calculation:
            return "function"
        case .clipboard:
            return "doc.on.clipboard.fill"
        case .window:
            return "macwindow"
        case .quicklink:
            return "link"
        case .extensionGroup:
            return "puzzlepiece.extension"
        }
    }
}

/// Renders the actual app icon from the bundle URL
private struct AppIconView: View {
    let url: URL

    var body: some View {
        let icon = NSWorkspace.shared.icon(forFile: url.path)
        Image(nsImage: icon)
            .resizable()
            .aspectRatio(contentMode: .fit)
    }
}

/// Renders the app icon for a window's owning app by bundle identifier
private struct WindowAppIconView: View {
    let bundleIdentifier: String

    var body: some View {
        if let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) {
            let icon = NSWorkspace.shared.icon(forFile: appURL.path)
            Image(nsImage: icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
        } else {
            Image(systemName: "macwindow")
                .font(.system(size: 16))
                .foregroundColor(.secondary)
                .frame(width: 28, height: 28)
        }
    }
}
