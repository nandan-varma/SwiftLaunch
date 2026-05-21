# SwiftLaunch ROADMAP

This roadmap is a living implementation log. Each phase includes deliverables, file targets, validation steps, and completion criteria. As work is implemented, items are checked off and the status block is updated.

## Status

- Current phase: Phase 3 - Architecture foundations
- In progress: Provider pipeline + visibility policy
- Last updated: 2026-02-21

## Phase 0 - Project bootstrap and scaffolding

### Goals

- Establish a clean repository layout.
- Create core folders that match the architecture.
- Add base application entry points and placeholder modules.
- Provide build/run notes.

### Deliverables

- [x] Create the SwiftLaunch project directory
- [x] Add base folder structure matching architecture
- [x] Add core Swift files: SwiftLaunchApp, AppDelegate, ContentView
- [x] Add ROADMAP.md and update status
- [x] Add build and run scripts at repo root
- [x] Generate Xcode project via XcodeGen

### Files

- `SwiftLaunch/SwiftLaunchApp.swift`
- `SwiftLaunch/AppDelegate.swift`
- `SwiftLaunch/Views/ContentView.swift`
- `SwiftLaunch/ROADMAP.md`
- `build.sh`
- `run.sh`
- `SwiftLaunch/project.yml`

### Validation

- Project directory exists
- Files compile (placeholder content accepted)

### Completion criteria

- Folder structure created
- Initial entry points added
- ROADMAP updated

## Phase 1 - Launcher window and hotkey

### Goals

- Add overlay window with blur/vibrancy.
- Register global hotkey and toggle window.
- Add base SwiftUI view for the launcher.

### Deliverables

- [x] `HotkeyService` using CGEventTap
- [x] Overlay `NSWindow` with blur background
- [x] Toggle logic + escape/click-outside close

### Files

- `SwiftLaunch/Services/HotkeyService.swift`
- `SwiftLaunch/AppDelegate.swift`
- `SwiftLaunch/Views/ContentView.swift`

### Validation

- Hotkey shows/hides the overlay
- Window is centered and non-activating until shown

### Completion criteria

- Hotkey works consistently
- Overlay renders correctly

## Phase 2 - Search model and results list

### Goals

- Implement SearchManager and SearchViewModel
- Build sectioned results list with keyboard navigation

### Deliverables

- [x] `SearchManager` stub with in-memory dataset
- [x] `SearchViewModel` + debounced query updates
- [x] Sectioned results UI

### Files

- `SwiftLaunch/Services/SearchManager.swift`
- `SwiftLaunch/ViewModels/SearchViewModel.swift`
- `SwiftLaunch/Models/SearchItem.swift`
- `SwiftLaunch/Models/SearchSection.swift`
- `SwiftLaunch/Views/ResultsListView.swift`

### Validation

- Typing updates results
- Arrow keys change selection

### Completion criteria

- Search UI feels responsive (<50ms for in-memory data)

## Phase 3 - Architecture foundations

### Goals

- Establish clean domain/application/infrastructure layering
- Add search provider pipeline and visibility policy
- Centralize actions and settings access for maintainability

### Deliverables

- [ ] `SearchProvider` protocol with Apps/Windows/Extensions/Quicklinks implementations
- [ ] `SearchPipeline` composing providers, filtering, and ranking
- [ ] `VisibilityPolicy` for enabled/disabled items (app/extension/command)
- [ ] `ActionResolver` for search item execution
- [ ] `SettingsStore` protocol with `UserDefaultsSettingsStore`
- [ ] `AppContainer`/composition root for dependency injection

### Files

- `SwiftLaunch/Protocols/SearchProvider.swift`
- `SwiftLaunch/Services/SearchPipeline.swift`
- `SwiftLaunch/Services/VisibilityPolicy.swift`
- `SwiftLaunch/Services/ActionResolver.swift`
- `SwiftLaunch/Services/SettingsStore.swift`
- `SwiftLaunch/AppContainer.swift`
- `SwiftLaunch/Services/SearchManager.swift`
- `SwiftLaunch/ViewModels/SearchViewModel.swift`

### Validation

- Search results are sourced via providers (apps/windows/extensions)
- Disabling items in Settings hides them consistently in search
- Actions execute through a single resolver path

### Completion criteria

- Architecture supports adding new providers without touching core search UI
- Settings and search use the same policy/store for visibility

## Phase 4 - Calculator mode

### Goals

- Detect math input
- Render calculator result view
- Add contextual actions

### Deliverables

- [ ] Math parser via NSExpression
- [ ] Calculator result UI
- [ ] Copy actions for result

### Files

- `SwiftLaunch/Views/CalculatorResultView.swift`
- `SwiftLaunch/Services/CalculatorService.swift`

### Validation

- Input like `152+165` shows `317`

### Completion criteria

- Calculator mode matches design goals

## Phase 5 - App and file search

### Goals

- Index Applications
- Integrate file search via Spotlight

### Deliverables

- [ ] `AppIndexer` background scan
- [ ] `FileIndexer` via NSMetadataQuery
- [ ] Cached search results

### Files

- `SwiftLaunch/Services/AppIndexer.swift`
- `SwiftLaunch/Services/FileIndexer.swift`

### Validation

- Search finds local apps
- File results appear for basic queries

### Completion criteria

- Search results update quickly with indexed data

## Phase 6 - Clipboard history

### Goals

- Track clipboard changes
- Present clipboard results

### Deliverables

- [ ] Clipboard polling service
- [ ] Result view for clipboard items

### Files

- `SwiftLaunch/Services/ClipboardService.swift`
- `SwiftLaunch/Models/ClipboardItem.swift`

### Validation

- Copying text adds item to history

### Completion criteria

- Clipboard items appear in search results

## Phase 7 - Plugins system

### Goals

- Define plugin protocol
- Load plugins from bundle directory
- Provide three sample plugins

### Deliverables

- [ ] `LaunchPlugin` protocol
- [ ] Plugin manager
- [ ] Clipboard, Quicklinks, Caffeinate plugins

### Files

- `SwiftLaunch/Plugins/LaunchPlugin.swift`
- `SwiftLaunch/Services/PluginManager.swift`
- `SwiftLaunch/Plugins/ClipboardPlugin.swift`
- `SwiftLaunch/Plugins/QuicklinksPlugin.swift`
- `SwiftLaunch/Plugins/CaffeinatePlugin.swift`

### Validation

- Plugins return results
- Plugin actions execute

### Completion criteria

- Plugin loader functional with sample plugins

## Phase 8 - Polish and UX

### Goals

- Animations, accessibility, theming
- Keyboard navigation improvements
- Section styling

### Deliverables

- [ ] Accessibility labels
- [ ] Smooth fade/slide animations
- [ ] Theme sync with system appearance

### Files

- `SwiftLaunch/Views/*`

### Validation

- VoiceOver highlights search results
- Smooth scroll and highlight animations

### Completion criteria

- UX aligns with Raycast-like polish

## Phase 9 - Testing and packaging

### Goals

- Unit + UI tests

### Deliverables

- [ ] XCTest targets with core tests
- [ ] Notarization script

### Files

- `SwiftLaunchTests/*`
- `SwiftLaunchUITests/*`

### Validation

- Tests pass locally

### Completion criteria

- App build ready for distribution
