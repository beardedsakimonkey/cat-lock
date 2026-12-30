import AppKit
import IOKit.hidsystem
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
func systemEvent(_ subtype: Int32, data: Int = 0) -> CGEvent {
    NSEvent.otherEvent(with: .systemDefined, location: .zero, modifierFlags: [],
                       timestamp: 0, windowNumber: 0, context: nil,
                       subtype: Int16(subtype), data1: data, data2: 0)!.cgEvent!
}
for state in [0x0a00, 0x0a01, 0x0b00] { // Press, repeat, release
    let media = systemEvent(NX_SUBTYPE_AUX_CONTROL_BUTTONS, data: (16 << 16) | state)
    precondition(KeyboardLock.mask & (1 << media.type.rawValue) != 0)
    precondition(KeyboardLock.filter(proxy, media.type, media, context) == nil)
}
for subtype in [NX_SUBTYPE_AUX_MOUSE_BUTTONS, NX_SUBTYPE_POWER_KEY] {
    let other = systemEvent(subtype)
    precondition(KeyboardLock.filter(proxy, other.type, other, context)?.takeUnretainedValue() === other)
}
precondition(!interrupted && presses == 3)
for type in [CGEventType.tapDisabledByTimeout, .tapDisabledByUserInput] {
    interrupted = false
    _ = KeyboardLock.filter(proxy, type, event, context)
    precondition(interrupted && !lock.isLocked)
}
precondition(presses == 3)
print("Keyboard, media key, feedback, pointer, and interruption checks passed.")
