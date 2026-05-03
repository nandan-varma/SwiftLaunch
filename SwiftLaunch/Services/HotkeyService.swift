import AppKit
import ApplicationServices

final class HotkeyService {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private let hotkeyKeyCode: CGKeyCode = 49
    private let hotkeyFlags: CGEventFlags = .maskAlternate

    func start() {
        guard eventTap == nil else { return }

        guard ensureAccessibilityPermissions() else {
            NotificationCenter.default.post(name: .hotkeyPermissionRequired, object: nil)
            return
        }

        let callback: CGEventTapCallBack = { proxy, type, event, refcon in
            let service = Unmanaged<HotkeyService>.fromOpaque(refcon!).takeUnretainedValue()
            return service.handleEvent(proxy: proxy, type: type, event: event)
        }

        let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
        let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        )

        guard let tap else { return }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)

        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
            CGEvent.tapEnable(tap: tap, enable: true)
        }
    }

    func stop() {
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }
        runLoopSource = nil
        eventTap = nil
    }

    private func ensureAccessibilityPermissions() -> Bool {
        if AXIsProcessTrusted() {
            return true
        }

        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            restartEventTap()
            return Unmanaged.passUnretained(event)
        }

        guard type == .keyDown else {
            return Unmanaged.passUnretained(event)
        }

        let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
        let flags = event.flags
        if keyCode == hotkeyKeyCode, isHotkeyFlags(flags) {
            NotificationCenter.default.post(name: .hotkeyPressed, object: nil)
            return Unmanaged.passUnretained(event)
        }

        return Unmanaged.passUnretained(event)
    }

    private func isHotkeyFlags(_ flags: CGEventFlags) -> Bool {
        let permitted: CGEventFlags = [.maskAlternate, .maskShift, .maskControl, .maskCommand, .maskAlphaShift]
        let allowedFlags = flags.intersection(permitted)
        return allowedFlags.contains(hotkeyFlags)
    }

    private func restartEventTap() {
        stop()
        start()
    }
}

extension Notification.Name {
    static let hotkeyPressed = Notification.Name("SwiftLaunchHotkeyPressed")
    static let hotkeyPermissionRequired = Notification.Name("SwiftLaunchHotkeyPermissionRequired")
}
