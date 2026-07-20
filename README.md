# SwiftLaunch

A Raycast/Alfred-style launcher for macOS, built from scratch in Swift. A global hotkey shows a floating overlay window; type to search apps, files, or math expressions.

## Phases completed

- ✅ Phase 0: Repo + XcodeGen scaffolding
- ✅ Phase 1: `HotkeyService` via `CGEventTap`; overlay `NSWindow` with vibrancy/blur; toggle on hotkey, close on escape/click-outside
- ✅ Phase 2: Search model + results list
- ✅ Phase 3: App launching
- 🔄 Phase 4: Calculator mode (math expression detection — in progress)

See [`SwiftLaunch/ROADMAP.md`](SwiftLaunch/ROADMAP.md) for the full implementation log.

## Architecture

- `HotkeyService` — global hotkey registration via `CGEventTap`, the same low-level mechanism system-wide hotkey tools use to intercept key events before any app gets them
- `AppDelegate` — manages the non-activating overlay `NSWindow` with system vibrancy/blur, so it appears without stealing keyboard focus from whatever was frontmost
- SwiftUI views for the search UI, backed by a search model and results list
- XcodeGen (`SwiftLaunch/project.yml`) for reproducible Xcode project generation

## Requirements

- macOS 14+
- Xcode 15+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Getting started

```bash
./build.sh   # generates the Xcode project via XcodeGen and builds
./run.sh     # launches the built app
```

## Built with

- Swift + SwiftUI + AppKit
- `CGEventTap` — global hotkey
- `NSWindow` — non-activating overlay with vibrancy
- XcodeGen — reproducible Xcode project generation

## Key decisions

- **`CGEventTap` over an `NSEvent` global monitor** — a global monitor only observes events after other apps have already had first refusal; an event tap intercepts at a lower level, which is what makes the hotkey feel instant and reliable
- **A non-activating overlay window** — stealing focus on every hotkey press would interrupt whatever the user was doing before they've even typed a query
- **XcodeGen over a hand-maintained `.xcodeproj`** — a generated project file from `project.yml` is reviewable as plain text and regenerable, instead of a binary-ish file that's painful to diff or merge
