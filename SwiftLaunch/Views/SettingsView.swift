import SwiftUI
import AppKit
import ServiceManagement

private struct ExtensionDataSource {
    static let bundles: [LocalExtensionBundle] = [
        LocalExtensionBundle(
            id: "core.commands",
            name: "Core Commands",
            commands: [
                LocalExtensionCommand(
                    id: "open-settings",
                    title: "Open Settings",
                    subtitle: "Preferences"
                )
            ],
            quicklinks: []
        ),
        LocalExtensionBundle(
            id: "core.quicklinks",
            name: "Quicklinks",
            commands: [],
            quicklinks: [
                LocalExtensionQuicklink(
                    id: "swift-launch",
                    title: "SwiftLaunch",
                    subtitle: "Open project website",
                    url: "https://example.com"
                ),
                LocalExtensionQuicklink(
                    id: "docs",
                    title: "Documentation",
                    subtitle: "Open docs",
                    url: "https://example.com/docs"
                )
            ]
        )
    ]
}

private struct LocalExtensionBundle: Hashable {
    let id: String
    let name: String
    let commands: [LocalExtensionCommand]
    let quicklinks: [LocalExtensionQuicklink]
}

private struct LocalExtensionCommand: Hashable {
    let id: String
    let title: String
    let subtitle: String?
}

private struct LocalExtensionQuicklink: Hashable {
    let id: String
    let title: String
    let subtitle: String?
    let url: String
}

private struct LocalAppInfo: Hashable {
    let bundleIdentifier: String
    let name: String
    let url: URL
}

struct SettingsView: View {
    @AppStorage("startAtLogin") private var startAtLogin = false
    @AppStorage("closeAfterAction") private var closeAfterAction = true
    @AppStorage("showOnAllSpaces") private var showOnAllSpaces = true
    @AppStorage("centerOnShow") private var centerOnShow = true
    @AppStorage("hotkeyLabel") private var hotkeyLabel = "Option + Space"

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

            ExtensionsSettingsTab()
                .tabItem {
                    Label("Extensions", systemImage: "puzzlepiece.extension")
                }
        }
        .frame(width: 640, height: 480)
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
    private let extensions = ExtensionDataSource.bundles
    @State private var searchText = ""
    @State private var apps: [LocalAppInfo] = []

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
                ApplicationsBundleRow(apps: filteredApps)
                ForEach(filteredExtensions, id: \.id) { bundle in
                    ExtensionBundleRow(bundle: bundle)
                }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
        .onAppear {
            reloadApps()
        }
    }

    private var filteredExtensions: [LocalExtensionBundle] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return extensions }
        let needle = trimmed.lowercased()
        return extensions.filter { bundle in
            bundle.name.lowercased().contains(needle)
                || bundle.id.lowercased().contains(needle)
                || bundle.commands.contains { $0.title.lowercased().contains(needle) }
                || bundle.quicklinks.contains { $0.title.lowercased().contains(needle) }
        }
    }

    private var filteredApps: [LocalAppInfo] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return apps }
        let needle = trimmed.lowercased()
        return apps.filter { app in
            app.name.lowercased().contains(needle) || app.bundleIdentifier.lowercased().contains(needle)
        }
    }

    private func reloadApps() {
        apps = AppManager.shared.fetchApps(query: "", windowCounts: [:]).map { info in
            LocalAppInfo(
                bundleIdentifier: info.bundleIdentifier,
                name: info.name,
                url: info.url
            )
        }
    }
}

private struct ExtensionBundleRow: View {
    let bundle: LocalExtensionBundle

    var body: some View {
        DisclosureGroup {
            ForEach(bundle.commands, id: \.id) { command in
                ExtensionItemRow(
                    icon: "terminal",
                    title: command.title,
                    detail: command.subtitle ?? "Command",
                    badge: "Command",
                    isOn: bindingForCommand(bundleID: bundle.id, commandID: command.id)
                )
            }
            ForEach(bundle.quicklinks, id: \.id) { quicklink in
                ExtensionItemRow(
                    icon: "link",
                    title: quicklink.title,
                    detail: quicklink.subtitle ?? quicklink.url,
                    badge: "Quicklink",
                    isOn: bindingForCommand(bundleID: bundle.id, commandID: quicklink.id)
                )
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "puzzlepiece.extension.fill")
                    .foregroundColor(.accentColor)
                    .font(.system(size: 14))
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: 1) {
                    Text(bundle.name)
                        .font(.system(size: 13, weight: .medium))
                    Text(bundleSummary)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()

            Toggle("", isOn: bindingForExtension(bundleID: bundle.id))
                .labelsHidden()
                .toggleStyle(.checkbox)
                .controlSize(.small)
            }
            .padding(.vertical, 2)
        }
    }

    private var bundleSummary: String {
        let cmdCount = bundle.commands.count
        let linkCount = bundle.quicklinks.count
        var parts: [String] = []
        if cmdCount > 0 {
            parts.append("\(cmdCount) command\(cmdCount == 1 ? "" : "s")")
        }
        if linkCount > 0 {
            parts.append("\(linkCount) quicklink\(linkCount == 1 ? "" : "s")")
        }
        return parts.isEmpty ? "Extension" : parts.joined(separator: ", ")
    }

    private func bindingForExtension(bundleID: String) -> Binding<Bool> {
        Binding(
            get: { enabledValue(key: "ext.enabled.\(bundleID)") },
            set: { UserDefaults.standard.set($0, forKey: "ext.enabled.\(bundleID)") }
        )
    }

    private func bindingForCommand(bundleID: String, commandID: String) -> Binding<Bool> {
        Binding(
            get: { enabledValue(key: "cmd.enabled.\(bundleID).\(commandID)") },
            set: { UserDefaults.standard.set($0, forKey: "cmd.enabled.\(bundleID).\(commandID)") }
        )
    }

    private func enabledValue(key: String) -> Bool {
        if UserDefaults.standard.object(forKey: key) == nil { return true }
        return UserDefaults.standard.bool(forKey: key)
    }
}

private struct ApplicationsBundleRow: View {
    let apps: [LocalAppInfo]
    @State private var isExpanded = true

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            ForEach(apps, id: \.bundleIdentifier) { app in
                ApplicationRow(app: app, isOn: bindingForApp(bundleID: app.bundleIdentifier))
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "square.grid.2x2.fill")
                    .foregroundColor(.accentColor)
                    .font(.system(size: 14))
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: 1) {
                    Text("Applications")
                        .font(.system(size: 13, weight: .medium))
                    Text("\(apps.count) app\(apps.count == 1 ? "" : "s")")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding(.vertical, 2)
        }
    }

    private func bindingForApp(bundleID: String) -> Binding<Bool> {
        Binding(
            get: { enabledValue(key: "app.enabled.\(bundleID)") },
            set: { UserDefaults.standard.set($0, forKey: "app.enabled.\(bundleID)") }
        )
    }

    private func enabledValue(key: String) -> Bool {
        if UserDefaults.standard.object(forKey: key) == nil { return true }
        return UserDefaults.standard.bool(forKey: key)
    }
}

private struct ExtensionItemRow: View {
    let icon: String
    let title: String
    let detail: String
    let badge: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.secondary)
                .font(.system(size: 11))
                .frame(width: 16)

            Text(title)
                .font(.system(size: 12))

            Text(detail)
                .font(.system(size: 11))
                .foregroundColor(.secondary)

            Spacer()

            Text(badge)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.primary.opacity(0.06))
                )

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.checkbox)
                .controlSize(.mini)
        }
        .padding(.vertical, 1)
    }
}

private struct ApplicationRow: View {
    let app: LocalAppInfo
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 8) {
            AppBadgeIcon(url: app.url)
                .frame(width: 20, height: 20)

            VStack(alignment: .leading, spacing: 1) {
                Text(app.name)
                    .font(.system(size: 12))
                Text(app.bundleIdentifier)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.checkbox)
                .controlSize(.mini)
        }
        .padding(.vertical, 1)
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
