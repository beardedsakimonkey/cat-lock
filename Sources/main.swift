import AppKit
import ApplicationServices

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let keyboard = KeyboardLock()
    private lazy var feedback = LockFeedback()
    private let item = NSStatusBar.system.statusItem(withLength: 32)
    private var monitor: Timer?
    private var requestedAccess = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let button = item.button else {
            NSApp.terminate(nil)
            return
        }
        button.target = self
        button.action = #selector(click)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        keyboard.onBlockedPress = { [weak self] in
            // Keep window work outside the event tap callback.
            DispatchQueue.main.async {
                guard let self, self.keyboard.isLocked else { return }
                self.feedback.show()
            }
        }
        keyboard.onInterruption = { [weak self] in self?.refresh() }
        refresh()
        if CommandLine.arguments.contains("--request-access") && !AXIsProcessTrusted() {
            requestAccess()
        }
    }

    private func requestAccess() {
        requestedAccess = true
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        _ = AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    private func refresh() {
        let locked = keyboard.isLocked
        let label = locked ? "Keyboard locked. Click to unlock." : "Keyboard unlocked. Click to lock."
        if !locked { feedback.hide() }
        item.button?.image = LockIcon.image(locked: locked, label: label)
        item.button?.toolTip = "Cat Lock — " + label + " Right-click for options."
        item.button?.setAccessibilityLabel("Cat Lock. " + label)
        monitor?.invalidate()
        monitor = nil
        if locked {
            // Catch a lost tap or revoked permission even without a callback.
            monitor = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                guard let self else { return }
                if !self.keyboard.isLocked || !AXIsProcessTrusted() || !self.item.isVisible {
                    self.unlock()
                }
            }
        }
    }

    @objc private func click() {
        if NSApp.currentEvent?.type == .rightMouseUp, let button = item.button {
            let menu = NSMenu()
            let toggleItem = menu.addItem(withTitle: keyboard.isLocked ? "Unlock Keyboard" : "Lock Keyboard",
                                          action: #selector(toggle), keyEquivalent: "")
            toggleItem.target = self
            menu.addItem(.separator())
            menu.addItem(withTitle: "Quit Cat Lock", action: #selector(NSApplication.terminate(_:)),
                         keyEquivalent: "").target = NSApp
            menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.minY), in: button)
        } else {
            toggle()
        }
    }

    private func unlock() {
        keyboard.stop()
        refresh()
    }

    private var permissionPane: String {
        if #available(macOS 27, *) { return "Device Control and Data Access" }
        return "Accessibility"
    }

    @objc private func toggle() {
        if keyboard.isLocked {
            unlock()
            return
        }
        let started = keyboard.start()
        refresh()
        guard !started else { return }

        NSApp.activate(ignoringOtherApps: true)
        if !AXIsProcessTrusted() && !requestedAccess {
            requestAccess()
            return
        }

        let alert = NSAlert()
        alert.messageText = "Keyboard is still unlocked"
        if !AXIsProcessTrusted() {
            alert.informativeText = "Turn on Cat Lock in Privacy & Security → \(permissionPane). If it already appears enabled, remove Cat Lock from the list and add it again. Then click the keyboard icon."
            alert.addButton(withTitle: "Open System Settings")
            alert.addButton(withTitle: "Cancel")
            if alert.runModal() == .alertFirstButtonReturn,
               let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
            return
        }
        alert.informativeText = "Cat Lock could not filter keyboard input. Check \(permissionPane) in System Settings, then quit and reopen Cat Lock."
        alert.runModal()
    }

    func applicationWillTerminate(_ notification: Notification) {
        keyboard.stop()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
