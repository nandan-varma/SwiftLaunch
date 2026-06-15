import AppKit
import Foundation
import os.log

final class AppManager {
    static let shared = AppManager()
    private let logger = Logger(subsystem: "com.nandanvarma.SwiftLaunch", category: "AppManager")

    private let applicationDirectories: [URL] = [
        URL(fileURLWithPath: "/Applications", isDirectory: true),
        URL(fileURLWithPath: "/System/Applications", isDirectory: true),
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications", isDirectory: true)
    ]

    func fetchApps(query: String, windowCounts: [String: Int]) -> [AppInfo] {
        let runningApps = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular && !$0.isTerminated }

        var appsByBundle: [String: AppInfo] = [:]

        for directory in applicationDirectories where FileManager.default.fileExists(atPath: directory.path) {
            guard let urls = try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else {
                logger.warning("Failed to read directory: \(directory.path)")
                continue
            }

            for url in urls where url.pathExtension == "app" {
                guard let bundle = Bundle(url: url) else {
                    logger.warning("Failed to load bundle: \(url.path)")
                    continue
                }
                guard let bundleIdentifier = bundle.bundleIdentifier else {
                    logger.warning("Bundle missing identifier: \(url.path)")
                    continue
                }
                let name = (bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
                    ?? (bundle.object(forInfoDictionaryKey: "CFBundleName") as? String)
                    ?? url.deletingPathExtension().lastPathComponent

                let windowCount = windowCounts[bundleIdentifier] ?? 0
                let info = AppInfo(
                    bundleIdentifier: bundleIdentifier,
                    name: name,
                    url: url,
                    isRunning: false,
                    windowCount: windowCount
                )
                appsByBundle[bundleIdentifier] = info
            }
        }

        for app in runningApps {
            guard let bundleIdentifier = app.bundleIdentifier else { continue }
            guard let url = app.bundleURL else { continue }
            let windowCount = windowCounts[bundleIdentifier] ?? 0
            let info = AppInfo(
                bundleIdentifier: bundleIdentifier,
                name: app.localizedName ?? bundleIdentifier,
                url: url,
                isRunning: true,
                windowCount: windowCount
            )
            appsByBundle[bundleIdentifier] = info
        }

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let lowercased = trimmed.lowercased()

        var apps = Array(appsByBundle.values)
        if !lowercased.isEmpty {
            apps = apps.filter { info in
                info.name.lowercased().contains(lowercased) || info.bundleIdentifier.lowercased().contains(lowercased)
            }
        }

        apps.sort { lhs, rhs in
            if lhs.isRunning != rhs.isRunning {
                return lhs.isRunning && !rhs.isRunning
            }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }

        return Array(apps.prefix(Constants.Search.maxResults))
    }
}
