import SwiftUI
import AppKit
import ServiceManagement
import Foundation

struct SettingsView: View {
    @AppStorage(Constants.UserDefaultsKeys.startAtLogin) private var startAtLogin = false
    @AppStorage(Constants.UserDefaultsKeys.closeAfterAction) private var closeAfterAction = true
    @AppStorage(Constants.UserDefaultsKeys.showOnAllSpaces) private var showOnAllSpaces = true
    @AppStorage(Constants.UserDefaultsKeys.centerOnShow) private var centerOnShow = true
    @AppStorage(Constants.UserDefaultsKeys.hotkeyLabel) private var hotkeyLabel = Constants.Hotkey.defaultLabel
    @StateObject private var settingsState = SettingsState()

    var body: some View {
        TabView {
            GeneralSettingsTab(
                startAtLogin: $startAtLogin,
                closeAfterAction: $closeAfterAction,
                showOnAllSpaces: $showOnAllSpaces,
                centerOnShow: $centerOnShow,
                hotkeyLabel: hotkeyLabel,
                updateLoginItem: updateLoginItem,
                syncLoginItemStatus: syncLoginItemStatus
            )
            .tabItem {
                Label("General", systemImage: "gearshape")
            }

            ExtensionsSettingsTab(settingsState: settingsState)
                .tabItem {
                    Label("Extensions", systemImage: "puzzlepiece.extension")
                }
        }
        .frame(width: Constants.Settings.width, height: Constants.Settings.height)
    }

    private func updateLoginItem(enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                startAtLogin = false
            }
        } else {
            startAtLogin = false
        }
    }

    private func syncLoginItemStatus() {
        if #available(macOS 13.0, *) {
            startAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}

// MARK: - General Tab

private struct GeneralSettingsTab: View {
    @Binding var startAtLogin: Bool
    @Binding var closeAfterAction: Bool
    @Binding var showOnAllSpaces: Bool
    @Binding var centerOnShow: Bool
    let hotkeyLabel: String
    let updateLoginItem: (Bool) -> Void
    let syncLoginItemStatus: () -> Void

    var body: some View {
        Form {
            Section("Behavior") {
                Toggle("Start at login", isOn: $startAtLogin)
                    .onChange(of: startAtLogin) { value in
                        updateLoginItem(value)
                    }
                    .onAppear {
                        syncLoginItemStatus()
                    }

                Toggle("Close after action", isOn: $closeAfterAction)
            }

            Section("Window") {
                Toggle("Show on all Spaces", isOn: $showOnAllSpaces)
                Toggle("Center on show", isOn: $centerOnShow)
            }

            Section("Keyboard Shortcut") {
                LabeledContent("Activation hotkey") {
                    Text(hotkeyLabel)
                        .foregroundColor(.secondary)
                }
            }

            Section {
                HStack {
                    Text("SwiftLaunch")
                    Spacer()
                    Text("Version 1.0")
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Extensions Tab

private struct ExtensionsSettingsTab: View {
    @ObservedObject var settingsState: SettingsState
    @State private var searchText = ""
    @State private var catalog: [ExtensionDescriptor] = []

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 12))
                TextField("Search extensions…", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            // Extension list
            List {
                ForEach(filteredCatalog, id: \.id) { descriptor in
                    ExtensionDescriptorRow(descriptor: descriptor, settingsState: settingsState)
                }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
        .onAppear {
            reloadCatalog()
        }
    }

    private var filteredCatalog: [ExtensionDescriptor] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return catalog }
        let needle = trimmed.lowercased()
        return catalog.compactMap { descriptor in
            let filteredEntries = descriptor.entries.filter { entry in
                entry.title.lowercased().contains(needle)
                    || (entry.subtitle?.lowercased().contains(needle) ?? false)
            }
            let matchesDescriptor = descriptor.name.lowercased().contains(needle)
                || descriptor.id.lowercased().contains(needle)
            if matchesDescriptor || !filteredEntries.isEmpty {
                return descriptor.with(entries: filteredEntries, children: descriptor.children)
            }
            return nil
        }
    }

    private func reloadCatalog() {
        let builder = AppContainer.shared.catalogBuilder
        catalog = builder.buildCatalog(query: "", windowCounts: [:])
    }
}

private struct ExtensionDescriptorRow: View {
    let descriptor: ExtensionDescriptor
    @ObservedObject var settingsState: SettingsState
    @State private var isExpanded = true

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            ForEach(descriptor.entries, id: \.id) { entry in
                ExtensionEntryRow(entry: entry, parentID: descriptor.id, settingsState: settingsState)
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "puzzlepiece.extension.fill")
                    .foregroundColor(.accentColor)
                    .font(.system(size: 14))
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: 1) {
                    Text(descriptor.name)
                        .font(.system(size: 13, weight: .medium))
                    Text(descriptorSummary)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Toggle("", isOn: settingsState.binding(for: "ext.enabled.\(descriptor.id)", defaultValue: true))
                    .labelsHidden()
                    .toggleStyle(.checkbox)
                    .controlSize(.small)
            }
            .padding(.vertical, 2)
        }
    }

    private var descriptorSummary: String {
        let entriesCount = descriptor.entries.count
        if entriesCount == 0 {
            return "Extension"
        }
        return "\(entriesCount) item\(entriesCount == 1 ? "" : "s")"
    }

    private func enabledValue(key: String) -> Bool {
        if UserDefaults.standard.object(forKey: key) == nil { return true }
        return UserDefaults.standard.bool(forKey: key)
    }
}
private struct ExtensionEntryRow: View {
    let entry: ExtensionEntry
    let parentID: String
    @ObservedObject var settingsState: SettingsState

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: iconName)
                .foregroundColor(.secondary)
                .font(.system(size: 11))
                .frame(width: 16)

            if entry.kind == .application, let appURL = entry.appURL {
                AppBadgeIcon(url: appURL)
                    .frame(width: 16, height: 16)
            }

            Text(entry.title)
                .font(.system(size: 12))

            if let subtitle = entry.subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text(entry.kind.rawValue.capitalized)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.primary.opacity(0.06))
                )

            Toggle("", isOn: binding)
                .labelsHidden()
                .toggleStyle(.checkbox)
                .controlSize(.mini)
        }
        .padding(.vertical, 1)
    }

    private var iconName: String {
        switch entry.kind {
        case .command:
            return "terminal"
        case .quicklink:
            return "link"
        case .application:
            return "app.fill"
        }
    }

    private var binding: Binding<Bool> {
        switch entry.kind {
        case .application:
            if let bundleIdentifier = entry.bundleIdentifier {
                return settingsState.binding(for: "app.enabled.\(bundleIdentifier)", defaultValue: true)
            }
        case .command:
            let commandID = entry.id.replacingOccurrences(of: "cmd.\(parentID).", with: "")
            if !commandID.isEmpty {
                return settingsState.binding(for: "cmd.enabled.\(parentID).\(commandID)", defaultValue: true)
            }
        case .quicklink:
            let quicklinkID = entry.id.replacingOccurrences(of: "quicklink.\(parentID).", with: "")
            if !quicklinkID.isEmpty {
                return settingsState.binding(for: "cmd.enabled.\(parentID).\(quicklinkID)", defaultValue: true)
            }
        }

        return Binding(get: { true }, set: { _ in })
    }
}

private struct AppBadgeIcon: View {
    let url: URL

    var body: some View {
        let icon = NSWorkspace.shared.icon(forFile: url.path)
        Image(nsImage: icon)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .cornerRadius(4)
    }
}
