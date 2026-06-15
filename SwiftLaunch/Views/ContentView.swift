import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject private var viewModel = SearchViewModel()
    @FocusState private var isQueryFocused: Bool
    @AppStorage("closeAfterAction") private var closeAfterAction = true
    @State private var mouseMoveMonitor: Any?

    var body: some View {
        VStack(spacing: 0) {
            // Search field
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)

                TextField("Search apps and windows…", text: $viewModel.query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 22, weight: .regular))
                    .focused($isQueryFocused)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider()

            // Results
            ResultsListView(
                sections: viewModel.sections,
                selectedID: viewModel.selectedItem?.id,
                isKeyboardDriven: viewModel.isKeyboardDriven,
                onSelect: { item in
                    viewModel.select(item: item)
                },
                onMouseMoved: {
                    viewModel.clearKeyboardDriven()
                }
            )

            Divider()

            // Footer hints
            FooterHintsView()
        }
        .frame(width: Constants.Window.width, height: Constants.Window.height)
        .onAppear {
            isQueryFocused = true
            let vm = viewModel
            mouseMoveMonitor = NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { event in
                vm.clearKeyboardDriven()
                return event
            }
        }
        .onDisappear {
            if let monitor = mouseMoveMonitor {
                NSEvent.removeMonitor(monitor)
                mouseMoveMonitor = nil
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Constants.Notifications.focusSearch)) { _ in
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
            if closeAfterAction {
                NotificationCenter.default.post(name: Constants.Notifications.hideWindow, object: nil)
            }
        }
    }
}

private struct FooterHintsView: View {
    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                FooterChip(key: "↩")
                Text("Open")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 4) {
                FooterChip(key: "⌘K")
                Text("Actions")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 4) {
                FooterChip(key: "↑↓")
                Text("Navigate")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 4) {
                FooterChip(key: "esc")
                Text("Dismiss")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }
}

private struct FooterChip: View {
    let key: String

    var body: some View {
        Text(key)
            .font(.system(size: 10, weight: .medium, design: .rounded))
            .foregroundColor(.secondary)
            .padding(.vertical, 2)
            .padding(.horizontal, 5)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.primary.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
            )
    }
}
