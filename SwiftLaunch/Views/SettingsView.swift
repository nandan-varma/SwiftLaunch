import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @AppStorage("startAtLogin") private var startAtLogin = false
    @AppStorage("closeAfterAction") private var closeAfterAction = true
    @AppStorage("showOnAllSpaces") private var showOnAllSpaces = true
    @AppStorage("centerOnShow") private var centerOnShow = true
    @AppStorage("hotkeyLabel") private var hotkeyLabel = "Option + Space"

    var body: some View {
        Form {
            Section("General") {
                Toggle("Start at login", isOn: $startAtLogin)
                    .onChange(of: startAtLogin) { value in
                        updateLoginItem(enabled: value)
                    }
                    .onAppear {
                        syncLoginItemStatus()
                    }

                Toggle("Close after action", isOn: $closeAfterAction)

                Toggle("Show on all Spaces", isOn: $showOnAllSpaces)

                Toggle("Center on show", isOn: $centerOnShow)
            }

            Section("Hotkey") {
                LabeledContent("Activation hotkey") {
                    Text(hotkeyLabel)
                        .foregroundColor(.secondary)
                }
            }

            Section {
                HStack {
                    Text("SwiftLaunch")
                        .font(.headline)
                    Spacer()
                    Text("v1.0")
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 420, height: 340)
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
