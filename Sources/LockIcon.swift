import AppKit

enum LockIcon {
    static func image(locked: Bool, label: String) -> NSImage {
        let image = NSImage(size: NSSize(width: 24, height: 18), flipped: false) { _ in
            let body = NSBezierPath(roundedRect: NSRect(x: 1, y: 1, width: 22, height: 12),
                                    xRadius: 3, yRadius: 3)
            let ears = NSBezierPath()
            for x: CGFloat in [2, 22] {
                let direction: CGFloat = x == 2 ? 1 : -1
                ears.move(to: NSPoint(x: x, y: 12.25))
                ears.line(to: NSPoint(x: x, y: 16.25))
                ears.curve(to: NSPoint(x: x + direction * 1.6, y: 17),
                           controlPoint1: NSPoint(x: x, y: 17.3),
                           controlPoint2: NSPoint(x: x + direction * 0.8, y: 17.6))
                ears.line(to: NSPoint(x: x + direction * 8, y: 12.25))
                ears.close()
            }

            if locked {
                NSColor(srgbRed: 1, green: 0.62, blue: 0.12, alpha: 1).setFill()
                ears.fill()
                body.fill()
                NSColor.black.set()
                let shackle = NSBezierPath(roundedRect: NSRect(x: 9.5, y: 5, width: 5, height: 6.5),
                                           xRadius: 2.5, yRadius: 2.5)
                shackle.lineWidth = 1.5
                shackle.stroke()
                NSBezierPath(roundedRect: NSRect(x: 8, y: 2.5, width: 8, height: 5.5),
                             xRadius: 1.2, yRadius: 1.2).fill()
            } else {
                NSColor.black.set()
                ears.fill()
                body.lineWidth = 1.5
                body.stroke()
                for x in stride(from: 5, through: 17, by: 3) {
                    for y in [6, 9] {
                        NSBezierPath(roundedRect: NSRect(x: CGFloat(x), y: CGFloat(y), width: 2, height: 1.6),
                                     xRadius: 0.4, yRadius: 0.4).fill()
                    }
                }
                NSBezierPath(roundedRect: NSRect(x: 7, y: 3.25, width: 10, height: 1.5),
                             xRadius: 0.75, yRadius: 0.75).fill()
            }
            return true
        }
        image.isTemplate = !locked
        image.accessibilityDescription = label
        return image
    }
}
