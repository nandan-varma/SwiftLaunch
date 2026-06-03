# AGENTS.md

This repository contains a macOS Swift/SwiftUI app (SwiftLaunch) built with XcodeGen.
Use this guide when making changes or running automation.

## Repository layout

- `SwiftLaunch/` contains the app source.
- `SwiftLaunch/Views/` SwiftUI views.
- `SwiftLaunch/ViewModels/` view models.
- `SwiftLaunch/Services/` app services and managers.
- `SwiftLaunch/Services/Providers/` search providers.
- `SwiftLaunch/Models/` data models.
- `SwiftLaunch/Protocols/` protocols and interfaces.
- `SwiftLaunch/Extensions/` extension models, registry, defaults, catalog.
- `SwiftLaunch/AppContainer.swift` composition root.
- `build.sh` generates the Xcode project and builds the app.
- `run.sh` launches the built app.

## Build, lint, test

### Build

- Build (preferred): `./build.sh`
- Generate project only: `(cd SwiftLaunch && xcodegen)`
- Manual build: `xcodebuild -project SwiftLaunch/SwiftLaunch.xcodeproj -scheme SwiftLaunch -configuration Release -sdk macosx -derivedDataPath build/DerivedData CONFIGURATION_BUILD_DIR=build build`

### Run

- Run built app: `./run.sh`

### Lint

- No lint tools configured (no SwiftLint/SwiftFormat files found).
- If you add linting, document commands here.

### Tests

- No test targets exist yet.
- When tests are added, run all tests with:
  `xcodebuild -project SwiftLaunch/SwiftLaunch.xcodeproj -scheme SwiftLaunch -destination 'platform=macOS' test`
- Run a single test (when targets exist):
  `xcodebuild -project SwiftLaunch/SwiftLaunch.xcodeproj -scheme SwiftLaunch -destination 'platform=macOS' -only-testing:SwiftLaunchTests/YourTestCase/yourTestName test`

## Cursor / Copilot rules

- No `.cursor/rules`, `.cursorrules`, or `.github/copilot-instructions.md` files found.

## Code style guidelines

### Swift basics

- Use Swift 5 syntax with macOS 13.0 deployment target.
- Prefer `struct` for views, `final class` for services/view models.
- Use `@MainActor` for UI-bound view models and services touching AppKit.
- Prefer `private` for internal helpers and constants.
- Use protocols for interfaces and keep conforming types `final` when possible.

### Imports

- Keep imports minimal and explicit.
- Typical order: `import SwiftUI`, then `import AppKit`, then other frameworks.
- Do not use wildcard imports.

### Formatting

- Use 4-space indentation.
- Keep line length reasonable; wrap long argument lists.
- Use trailing closures only when it improves readability.
- Prefer explicit labels for clarity.
- Avoid non-ASCII whitespace; replace any U+00A0 with normal spaces.

### Naming

- Types: `UpperCamelCase` (e.g., `SearchViewModel`).
- Properties/functions: `lowerCamelCase` (e.g., `activateSelected`).
- Avoid abbreviations unless well-known (`URL`, `ID`).
- IDs should be stable and namespaced (e.g., `ext.bundle.command`).
- Prefix `UserDefaults` keys with a scope (`ext.enabled.*`, `cmd.enabled.*`, `app.enabled.*`).

### SwiftUI patterns

- Keep view bodies small; extract subviews when complexity grows.
- Use `@StateObject` for view model ownership in root views.
- Use `@AppStorage` for user settings keys; keep keys stable.
- Avoid `onAppear` side effects that leak global monitors.
- For input focus: use `@FocusState` with explicit focus control.
- Prefer `ObservableObject` view models with injected dependencies.

### AppKit integration

- Minimize global event taps/monitors; ensure they are removed on hide.
- Do not swallow events unless absolutely required.
- Keep activation policy and window behavior in `AppDelegate`.
- Use `.listenOnly` event taps for hotkeys; avoid swallowing events.

### Error handling

- Use `guard` for early exits; avoid deep nesting.
- Use `do/catch` around APIs that throw (e.g., ServiceManagement).
- On error, revert or reset settings to a safe state.
- Prefer typed fallbacks over silent failures for system APIs.

### Concurrency

- UI updates must run on the main actor.
- Use `DispatchQueue.main.async` only when necessary.
- Keep non-UI work off the main actor.

### Architecture notes

- Default extensions are shipped in code (no external SDK yet).
- Extension models live in `SwiftLaunch/Extensions/ExtensionModels.swift`.
- Extension catalog models live in `SwiftLaunch/Extensions/ExtensionCatalogModels.swift`.
- Registry in `SwiftLaunch/Extensions/ExtensionRegistry.swift` loads defaults.
- Default bundles defined in `SwiftLaunch/Extensions/DefaultExtensions.swift`.
- Catalog builder lives in `SwiftLaunch/Extensions/ExtensionCatalogBuilder.swift`.
- Search pipeline composes providers in `SwiftLaunch/Services/SearchPipeline.swift`.
- Providers live in `SwiftLaunch/Services/Providers/*` and implement `SearchProvider`.
- Visibility rules are centralized in `SwiftLaunch/Services/VisibilityPolicy.swift`.
- Settings access goes through `SwiftLaunch/Protocols/SettingsStore.swift`.
- Settings UI checkmarks use `SwiftLaunch/Services/SettingsState.swift`.
- Composition root is `SwiftLaunch/AppContainer.swift`.

### Search + actions

- `SearchItem` is the primary result model; keep new fields optional.
- `SearchItemKind` should include any new result types.
- `SearchViewModel.activateSelected()` delegates to `ActionResolver`.
- `ActionResolver` is the only place that executes actions.

### UI behavior constraints

- Launcher window is borderless; keep sizing in `AppDelegate` consistent with `ContentView`.
- Settings window should not steal focus from other apps unless required.
- When adding new commands, provide subtitles for search clarity.
- The launcher window size is defined in `ContentView` and `AppDelegate`.

### Settings

- Settings are SwiftUI-based (`SettingsView`).
- Login item support uses `SMAppService.mainApp` (macOS 13+).
- On settings toggles, update `UserDefaults` and keep behavior consistent.
- Extensions + applications live in a single settings list with checkmarks.

## Tips for agents

- Run `./build.sh` after changes that affect compile-time errors.
- Keep `project.yml` as the single source of build settings.
- If you change window sizing, update both `AppDelegate` and `ContentView`.
- Avoid introducing external plugin SDKs yet; only default extensions are supported.
- Use the provider pipeline when adding new search sources.
