import AppKit
import CoreGraphics

public class EventTapManager {
    public static let shared = EventTapManager()

    private enum ModifierType {
        case none
        case command
        case option
        case control
    }

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var globalMonitor: Any?
    private var activeModifier: ModifierType = .none
    public var isSwitcherActive: Bool = false

    private var isSwitcherEnabled: Bool {
        UserDefaults.standard.object(forKey: "switcherEnabled") == nil ? true : UserDefaults.standard.bool(forKey: "switcherEnabled")
    }

    private var currentTrigger: ShortcutTrigger {
        let raw = UserDefaults.standard.string(forKey: "primaryShortcut") ?? ShortcutTrigger.commandTab.rawValue
        return ShortcutTrigger(rawValue: raw) ?? .commandTab
    }

    private var currentCustomSwitcherShortcut: KeyCombination {
        if let data = UserDefaults.standard.data(forKey: "customSwitcherKeyCombination"),
           let combo = try? JSONDecoder().decode(KeyCombination.self, from: data) {
            return combo
        }
        return KeyCombination(keyCode: 48, modifiers: NSEvent.ModifierFlags.control.rawValue)
    }

    private var currentScreenshotShortcut: KeyCombination {
        if let data = UserDefaults.standard.data(forKey: "screenshotKeyCombination"),
           let combo = try? JSONDecoder().decode(KeyCombination.self, from: data) {
            return combo
        }
        return KeyCombination.defaultScreenshot
    }

    private var currentActiveWindowShortcut: KeyCombination {
        if let data = UserDefaults.standard.data(forKey: "activeWindowKeyCombination"),
           let combo = try? JSONDecoder().decode(KeyCombination.self, from: data) {
            return combo
        }
        return KeyCombination.defaultActiveWindow
    }

    private var currentOCRShortcut: KeyCombination {
        if let data = UserDefaults.standard.data(forKey: "ocrKeyCombination"),
           let combo = try? JSONDecoder().decode(KeyCombination.self, from: data) {
            return combo
        }
        let code = UserDefaults.standard.object(forKey: "ocrKeyCode") != nil ? UInt16(UserDefaults.standard.integer(forKey: "ocrKeyCode")) : KeyCombination.defaultOCR.keyCode
        let mods = UserDefaults.standard.object(forKey: "ocrModifiers") != nil ? UInt(UserDefaults.standard.integer(forKey: "ocrModifiers")) : KeyCombination.defaultOCR.modifiers
        return KeyCombination(keyCode: code, modifiers: mods)
    }

    public var isListening: Bool {
        return eventTap != nil || globalMonitor != nil
    }

    private init() {}

    public func start() {
        stop()

        guard AXIsProcessTrusted() else {
            print("⚠️ EventTapManager: Accessibility permission not granted yet.")
            return
        }

        print("🚀 EventTapManager: Starting keyboard listeners...")

        // 1. Active CGEventTap
        let eventMask = (1 << CGEventType.keyDown.rawValue) |
                        (1 << CGEventType.keyUp.rawValue) |
                        (1 << CGEventType.flagsChanged.rawValue)

        let observer = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())

        let callback: CGEventTapCallBack = { proxy, type, event, refcon -> Unmanaged<CGEvent>? in
            guard let refcon = refcon else { return Unmanaged.passRetained(event) }
            let manager = Unmanaged<EventTapManager>.fromOpaque(refcon).takeUnretainedValue()
            return manager.handleEvent(proxy: proxy, type: type, event: event)
        }

        var tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: callback,
            userInfo: observer
        )

        if tap == nil {
            print("cghidEventTap unavailable, using cgSessionEventTap")
            tap = CGEvent.tapCreate(
                tap: .cgSessionEventTap,
                place: .headInsertEventTap,
                options: .defaultTap,
                eventsOfInterest: CGEventMask(eventMask),
                callback: callback,
                userInfo: observer
            )
        }

        if let tap = tap {
            self.eventTap = tap
            let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
            self.runLoopSource = source
            CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
            CGEvent.tapEnable(tap: tap, enable: true)
            print("✅ EventTapManager: CGEventTap connected.")
        }

        // 2. Global NSEvent monitor
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.flagsChanged, .keyDown]) { [weak self] event in
            self?.handleGlobalNSEvent(event)
        }
        print("✅ EventTapManager: Global monitor connected.")
    }

    public func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            if let source = runLoopSource {
                CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
            }
            eventTap = nil
            runLoopSource = nil
        }
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
        activeModifier = .none
        isSwitcherActive = false
    }

    private func handleGlobalNSEvent(_ event: NSEvent) {
        let isCmdHeld = event.modifierFlags.contains(.command)
        let isAltHeld = event.modifierFlags.contains(.option)
        let primary = currentTrigger

        if !isSwitcherActive {
            // Screenshot & OCR Triggers in Global Monitor
            if event.type == .keyDown {
                if currentScreenshotShortcut.matches(nsFlags: event.modifierFlags, keyCode: event.keyCode) {
                    DispatchQueue.main.async {
                        ScreenshotCoordinator.shared.startAreaCapture()
                    }
                    return
                }
                if currentActiveWindowShortcut.matches(nsFlags: event.modifierFlags, keyCode: event.keyCode) {
                    DispatchQueue.main.async {
                        ScreenshotCoordinator.shared.captureActiveWindow()
                    }
                    return
                }
                if currentOCRShortcut.matches(nsFlags: event.modifierFlags, keyCode: event.keyCode) {
                    DispatchQueue.main.async {
                        ScreenOCRCoordinator.shared.startSelection()
                    }
                    return
                }
            }

            if isSwitcherEnabled && event.type == .keyDown {
                if primary == .custom {
                    let custom = currentCustomSwitcherShortcut
                    if custom.matches(nsFlags: event.modifierFlags, keyCode: event.keyCode) {
                        let mods = NSEvent.ModifierFlags(rawValue: custom.modifiers)
                        activeModifier = mods.contains(.command) ? .command : (mods.contains(.option) ? .option : (mods.contains(.control) ? .control : .none))
                        isSwitcherActive = true
                        DispatchQueue.main.async {
                            SwitcherState.shared.show()
                        }
                    }
                } else if event.keyCode == 48 { // Tab
                    switch primary {
                    case .commandTab:
                        if isCmdHeld && !isAltHeld {
                            activeModifier = .command
                            isSwitcherActive = true
                            DispatchQueue.main.async {
                                SwitcherState.shared.show()
                            }
                        }
                    case .optionTab:
                        if isAltHeld && !isCmdHeld {
                            activeModifier = .option
                            isSwitcherActive = true
                            DispatchQueue.main.async {
                                SwitcherState.shared.show()
                            }
                        }
                    case .custom:
                        break
                    }
                }
            }
        } else {
            if event.type == .flagsChanged {
                let isCtrlHeld = event.modifierFlags.contains(.control)
                let released: Bool
                switch activeModifier {
                case .command: released = !isCmdHeld
                case .option:  released = !isAltHeld
                case .control: released = !isCtrlHeld
                case .none:    released = false
                }
                if released {
                    activeModifier = .none
                    isSwitcherActive = false
                    DispatchQueue.main.async {
                        SwitcherState.shared.commitSelection()
                    }
                }
            }
        }
    }

    private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passRetained(event)
        }

        let flags = event.flags
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let isCmdHeld = flags.contains(.maskCommand)
        let isAltHeld = flags.contains(.maskAlternate)
        let isShiftHeld = flags.contains(.maskShift)

        // When Switcher is VISIBLE
        if isSwitcherActive {
            if type == .flagsChanged {
                let isCtrlHeld = flags.contains(.maskControl)
                let released: Bool
                switch activeModifier {
                case .command: released = !isCmdHeld
                case .option:  released = !isAltHeld
                case .control: released = !isCtrlHeld
                case .none:    released = false
                }

                if released {
                    activeModifier = .none
                    isSwitcherActive = false
                    DispatchQueue.main.async {
                        SwitcherState.shared.commitSelection()
                    }
                    return nil
                }
            }

            if type == .keyDown {
                switch keyCode {
                case 48: // Tab
                    DispatchQueue.main.async {
                        if isShiftHeld {
                            SwitcherState.shared.cycleBackward()
                        } else {
                            SwitcherState.shared.cycleForward()
                        }
                    }
                    return nil

                case 123: // Left Arrow
                    DispatchQueue.main.async {
                        SwitcherState.shared.cycleBackward()
                    }
                    return nil

                case 124: // Right Arrow
                    DispatchQueue.main.async {
                        SwitcherState.shared.cycleForward()
                    }
                    return nil

                case 126: // Up Arrow
                    DispatchQueue.main.async {
                        SwitcherState.shared.moveUp()
                    }
                    return nil

                case 125: // Down Arrow
                    DispatchQueue.main.async {
                        SwitcherState.shared.moveDown()
                    }
                    return nil

                case 13: // W (Close window)
                    DispatchQueue.main.async {
                        SwitcherState.shared.closeWindow(at: SwitcherState.shared.selectedIndex)
                    }
                    return nil

                case 51: // Backspace
                    DispatchQueue.main.async {
                        if !SwitcherState.shared.searchText.isEmpty {
                            SwitcherState.shared.searchText.removeLast()
                        }
                    }
                    return nil

                case 53: // Escape (Cancel)
                    activeModifier = .none
                    isSwitcherActive = false
                    DispatchQueue.main.async {
                        SwitcherState.shared.dismiss()
                    }
                    return nil

                case 36: // Enter / Return
                    activeModifier = .none
                    isSwitcherActive = false
                    DispatchQueue.main.async {
                        SwitcherState.shared.commitSelection()
                    }
                    return nil

                default:
                    // Instant type-to-filter
                    if let characters = event.characters, !characters.isEmpty {
                        let str = characters.trimmingCharacters(in: .controlCharacters)
                        if !str.isEmpty {
                            DispatchQueue.main.async {
                                SwitcherState.shared.searchText += str
                                let filtered = SwitcherState.shared.filteredWindows
                                if SwitcherState.shared.selectedIndex >= filtered.count {
                                    SwitcherState.shared.selectedIndex = max(0, filtered.count - 1)
                                }
                            }
                            return nil
                        }
                    }
                }
            }
        } else {
            // When Switcher is NOT visible:
            // 1. Screenshot & Text Recognition (OCR) Screen Triggers
            if type == .keyDown {
                if currentScreenshotShortcut.matches(cgFlags: flags, keyCode: keyCode) {
                    DispatchQueue.main.async {
                        ScreenshotCoordinator.shared.startAreaCapture()
                    }
                    return nil
                }
                if currentActiveWindowShortcut.matches(cgFlags: flags, keyCode: keyCode) {
                    DispatchQueue.main.async {
                        ScreenshotCoordinator.shared.captureActiveWindow()
                    }
                    return nil
                }
                if currentOCRShortcut.matches(cgFlags: flags, keyCode: keyCode) {
                    DispatchQueue.main.async {
                        ScreenOCRCoordinator.shared.startSelection()
                    }
                    return nil // Intercept key event so special characters (like ∑ or †) are not typed
                }
            }

            // 2. Window Switcher Trigger
            if isSwitcherEnabled && type == .keyDown {
                let primary = currentTrigger
                if primary == .custom {
                    let custom = currentCustomSwitcherShortcut
                    if custom.matches(cgFlags: flags, keyCode: keyCode) {
                        let mods = NSEvent.ModifierFlags(rawValue: custom.modifiers)
                        activeModifier = mods.contains(.command) ? .command : (mods.contains(.option) ? .option : (mods.contains(.control) ? .control : .none))
                        isSwitcherActive = true
                        DispatchQueue.main.async {
                            SwitcherState.shared.show()
                        }
                        return nil
                    }
                } else if keyCode == 48 { // Tab
                    switch primary {
                    case .commandTab:
                        if isCmdHeld && !isAltHeld {
                            activeModifier = .command
                            isSwitcherActive = true
                            DispatchQueue.main.async {
                                SwitcherState.shared.show()
                            }
                            return nil
                        }
                    case .optionTab:
                        if isAltHeld && !isCmdHeld {
                            activeModifier = .option
                            isSwitcherActive = true
                            DispatchQueue.main.async {
                                SwitcherState.shared.show()
                            }
                            return nil
                        }
                    case .custom:
                        break
                    }
                }
            }
        }

        return Unmanaged.passRetained(event)
    }
}

private extension CGEvent {
    var characters: String? {
        var length = 0
        keyboardGetUnicodeString(maxStringLength: 0, actualStringLength: &length, unicodeString: nil)
        guard length > 0 else { return nil }
        var chars = [UniChar](repeating: 0, count: length)
        keyboardGetUnicodeString(maxStringLength: length, actualStringLength: &length, unicodeString: &chars)
        return String(utf16CodeUnits: chars, count: length)
    }
}
