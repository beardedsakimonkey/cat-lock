import ApplicationServices

final class KeyboardLock {
    private var tap: CFMachPort?
    var onBlockedPress: (() -> Void)?
    var onInterruption: (() -> Void)?

    var isLocked: Bool {
        guard let tap else { return false }
        return CFMachPortIsValid(tap) && CGEvent.tapIsEnabled(tap: tap)
    }

    static let mask = [CGEventType.keyDown, .keyUp, .flagsChanged].reduce(CGEventMask(0)) {
        $0 | (1 << $1.rawValue)
    }

    // The main run loop owns all tap operations. Never inspect or store key values.
    static let filter: CGEventTapCallBack = { _, type, event, context in
        switch type {
        case .keyDown:
            if let context {
                let lock = Unmanaged<KeyboardLock>.fromOpaque(context).takeUnretainedValue()
                lock.onBlockedPress?()
            }
            return nil
        case .keyUp, .flagsChanged:
            return nil
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let context {
                let lock = Unmanaged<KeyboardLock>.fromOpaque(context).takeUnretainedValue()
                lock.stop()
                lock.onInterruption?()
            }
        default:
            break
        }
        return Unmanaged.passUnretained(event)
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
