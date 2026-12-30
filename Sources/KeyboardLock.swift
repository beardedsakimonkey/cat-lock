import AppKit
import ApplicationServices
import IOKit.hidsystem

final class KeyboardLock {
    private var tap: CFMachPort?
    var onBlockedPress: (() -> Void)?
    var onInterruption: (() -> Void)?

    var isLocked: Bool {
        guard let tap else { return false }
        return CFMachPortIsValid(tap) && CGEvent.tapIsEnabled(tap: tap)
    }

    static let mask = CGEventMask(NSEvent.EventTypeMask([
        .keyDown, .keyUp, .flagsChanged, .systemDefined
    ]).rawValue)

    // The main run loop owns all tap operations. Never inspect or store key values.
    static let filter: CGEventTapCallBack = { _, type, event, context in
        switch type {
        case .keyDown:
            break
        // System events also include mouse buttons and power controls.
        case _ where type.rawValue == NSEvent.EventType.systemDefined.rawValue:
            guard let system = NSEvent(cgEvent: event),
                  system.subtype.rawValue == NX_SUBTYPE_AUX_CONTROL_BUTTONS else {
                return Unmanaged.passUnretained(event)
            }
            // Bits 8–15 contain the press state. Ignore the key code.
            guard (system.data1 >> 8) & 0xff == NX_KEYDOWN else { return nil }
        case .keyUp, .flagsChanged:
            return nil
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let context {
                let lock = Unmanaged<KeyboardLock>.fromOpaque(context).takeUnretainedValue()
                lock.stop()
                lock.onInterruption?()
            }
            return Unmanaged.passUnretained(event)
        default:
            return Unmanaged.passUnretained(event)
        }
        if let context {
            let lock = Unmanaged<KeyboardLock>.fromOpaque(context).takeUnretainedValue()
            lock.onBlockedPress?()
        }
        return nil
    }

    func start() -> Bool {
        stop()
        guard AXIsProcessTrusted(),
              let port = CGEvent.tapCreate(
                tap: .cgSessionEventTap, place: .headInsertEventTap,
                options: .defaultTap, eventsOfInterest: Self.mask,
                callback: Self.filter, userInfo: Unmanaged.passUnretained(self).toOpaque()
              ) else { return false }

        tap = port
        guard let source = CFMachPortCreateRunLoopSource(nil, port, 0) else {
            stop()
            return false
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        guard isLocked else {
            stop()
            return false
        }
        return true
    }

    func stop() {
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
            self.tap = nil
        }
    }

    deinit { stop() }
}
