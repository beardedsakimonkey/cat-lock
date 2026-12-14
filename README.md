# Cat Lock

A menu bar app for macOS 13 or later. It starts unlocked and has no Dock icon.

- Click the open lock to block keyboard input.
- Click the filled, closed lock to restore input.
- Right-click the icon to toggle the lock or quit. Quitting releases the keyboard.

On the first lock attempt, macOS asks for Accessibility access. Enable Cat Lock in
System Settings → Privacy & Security → Accessibility. Click the open lock again.
If needed, quit and reopen Cat Lock. Keep the app in the same location after approval.

## Build

Run `make run` with Xcode or the Command Line Tools installed. The app is built
in `build/Cat Lock.app` for the current Mac architecture. To install, quit any
running copy and move the bundle to ~/Applications before first use. Local builds
use ad hoc signing, so macOS may require fresh approval after a rebuild.
Use `make build SIGN_IDENTITY="Apple Development"` to sign with an installed
development identity instead.

## Verify

Run `make test` to check the event filter without blocking real input.
For a live check, open a blank TextEdit document, lock, type a few letters,
then unlock with the pointer. Only letters typed after unlocking should appear.

## Scope and recovery

Cat Lock drops key-down, key-up, and modifier change events in the current
login session. It does not read key values or save keystrokes. The mouse
and trackpad stay active. Special hardware controls, media keys, and secure
input may bypass the filter. This app is for accidental typing, not security.

If macOS disables the filter, Cat Lock returns to the unlocked state.
If the icon becomes inaccessible, use the pointer to open Activity Monitor
and quit CatLock.
