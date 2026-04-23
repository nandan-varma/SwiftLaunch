import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SearchViewModel()
    @FocusState private var isQueryFocused: Bool
    @State private var keyMonitor: Any?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.18))

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("SwiftLaunch")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    Spacer()
                    ShortcutGlyphsView()
                }

                TextField("Search apps, files, and commands", text: $viewModel.query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 20, weight: .medium))
                    .padding(.vertical, 12)
                    .padding(.horizontal, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.18))
                    )
                    .focused($isQueryFocused)

            ResultsListView(
                sections: viewModel.sections,
                selectedID: viewModel.selectedItem?.id,
                onSelect: { item in
                    viewModel.select(item: item)
                }
            )

                ShortcutHintsView()
            }
            .padding(22)
        }
        .frame(width: 640, height: 420)
        .padding(18)
        .onAppear {
            isQueryFocused = true
            startKeyMonitor()
        }
        .onDisappear {
            stopKeyMonitor()
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("SwiftLaunchFocusSearch"))) { _ in
            DispatchQueue.main.async {
                isQueryFocused = true
            }
        }
        .onMoveCommand { direction in
            switch direction {
            case .down:
                viewModel.moveSelection(direction: SearchViewModel.MoveDirection.down)
            case .up:
                viewModel.moveSelection(direction: SearchViewModel.MoveDirection.up)
            default:
                break
            }
        }
        .onSubmit {
            viewModel.activateSelected()
            NotificationCenter.default.post(name: Notification.Name("SwiftLaunchHideWindow"), object: nil)
        }
    }

    private func startKeyMonitor() {
        if keyMonitor != nil { return }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            switch event.keyCode {
            case 125:
                viewModel.moveSelection(direction: SearchViewModel.MoveDirection.down)
                return nil
            case 126:
                viewModel.moveSelection(direction: SearchViewModel.MoveDirection.up)
                return nil
            default:
                return event
            }
        }
    }

    private func stopKeyMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }
}

private struct ShortcutGlyphsView: View {
    var body: some View {
        HStack(spacing: 6) {
            ShortcutGlyph(text: "⌥")
            ShortcutGlyph(text: "Space")
        }
    }
}

private struct ShortcutHintsView: View {
    var body: some View {
        HStack(spacing: 8) {
            ShortcutChip(key: "↑")
            ShortcutChip(key: "↓", label: "Navigate")
            ShortcutChip(key: "↩", label: "Open")
            ShortcutChip(key: "⎋", label: "Close")
            Spacer()
        }
        .font(.system(size: 12, weight: .medium))
        .foregroundColor(.secondary)
    }
}

private struct ShortcutChip: View {
    let key: String
    var label: String? = nil

    var body: some View {
        HStack(spacing: 6) {
            ShortcutGlyph(text: key)
            if let label {
                Text(label)
            }
        }
    }
}

private struct ShortcutGlyph: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .padding(.vertical, 3)
            .padding(.horizontal, 6)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(0.22))
            )
    }
}
