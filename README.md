# Cat Lock

A menu bar app for macOS 13 or later. It starts unlocked and has no Dock icon.

- Click the cat keyboard icon to block keyboard input.
- Click the orange cat with a padlock to restore input.
- Right-click the icon to toggle the lock or quit. Quitting releases the keyboard.

Typing while locked shows a “Keyboard locked” message near the bottom of
the screen. It clears 1.2 seconds after the last key press or when you unlock.

On the first lock attempt, macOS asks for Accessibility access. Enable Cat Lock in
System Settings → Privacy & Security → Device Control and Data Access (Accessibility on older versions). Click the cat keyboard icon again.
If needed, quit and reopen Cat Lock. Keep the app in the same location after approval.

## Build

Run `make run` with Xcode or the Command Line Tools installed. The app is built
in `build/Cat Lock.app` for the current Mac architecture. To install, quit any
running copy and move the bundle to ~/Applications before first use. The build uses the first valid Apple Development identity by default.
Set SIGN_IDENTITY to select another certificate. Without a certificate the build
uses ad hoc signing, which can invalidate approval after a rebuild.
If the switch is on but access fails, remove Cat Lock from the list and add
the installed copy again.

## Verify

Run `make test` to check the event filter without blocking real input.
For a live check, open a blank TextEdit document, lock, type a few letters,
and press a volume key. The volume should stay the same. Unlock with the pointer. Only letters typed after unlocking should appear.

## Scope and recovery

Cat Lock blocks typing, modifier changes, and media keys such as volume and
play/pause when macOS sends them as auxiliary control events in the current
login session. It does not identify keys or save keystrokes. The mouse and
trackpad stay active. Hardware controls handled outside the session and
secure input may bypass the filter. This app is for accidental typing, not security.

If macOS disables the filter, Cat Lock returns to the unlocked state.
If the icon becomes inaccessible, use the pointer to open Activity Monitor
and quit CatLock.
