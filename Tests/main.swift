import ApplicationServices

let lock = KeyboardLock()
precondition(!lock.isLocked)
let context = Unmanaged.passUnretained(lock).toOpaque()
// The callback never uses the proxy. Exercise it without installing a global tap.
let proxy = OpaquePointer(context)
let event = CGEvent(source: nil)!
var presses = 0
lock.onBlockedPress = { presses += 1 }
var interrupted = false
lock.onInterruption = { interrupted = true }
for type in [CGEventType.keyDown, .keyUp, .flagsChanged] {
    precondition(KeyboardLock.mask & (1 << type.rawValue) != 0)
    precondition(KeyboardLock.filter(proxy, type, event, context) == nil)
}
for type in [CGEventType.leftMouseDown, .leftMouseUp, .rightMouseUp, .mouseMoved, .scrollWheel] {
    precondition(KeyboardLock.mask & (1 << type.rawValue) == 0)
    precondition(KeyboardLock.filter(proxy, type, event, context)?.takeUnretainedValue() === event)
}
precondition(!interrupted && presses == 1)
for type in [CGEventType.tapDisabledByTimeout, .tapDisabledByUserInput] {
    interrupted = false
    _ = KeyboardLock.filter(proxy, type, event, context)
    precondition(interrupted && !lock.isLocked)
}
precondition(presses == 1)
print("Keyboard, feedback, pointer, and interruption checks passed.")
