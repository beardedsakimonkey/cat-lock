import AppKit

final class LockFeedback {
    private let panel: NSPanel
    private var dismissal: Timer?

    init() {
        let bounds = NSRect(x: 0, y: 0, width: 204, height: 48)
        panel = NSPanel(contentRect: bounds, styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true

        let content = NSView(frame: bounds)
        content.wantsLayer = true
        content.layer?.backgroundColor = NSColor(white: 0.09, alpha: 0.95).cgColor
        content.layer?.cornerRadius = 16
        let label = NSTextField(labelWithString: "Keyboard locked")
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .white
        let icon = NSImageView(image: LockIcon.image(locked: true, label: ""))
        let row = NSStackView(views: [icon, label])
        row.spacing = 10
        row.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(row)
        NSLayoutConstraint.activate([
            row.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            row.centerYAnchor.constraint(equalTo: content.centerYAnchor)
        ])
        panel.contentView = content
    }

    func show() {
        if !panel.isVisible, let screen = NSScreen.main {
            let area = screen.visibleFrame
            panel.setFrameOrigin(NSPoint(x: area.midX - panel.frame.width / 2, y: area.minY + 64))
            panel.orderFrontRegardless()
        }
        let deadline = Date(timeIntervalSinceNow: 1.2)
        if let dismissal {
            dismissal.fireDate = deadline
        } else {
            let timer = Timer(fire: deadline, interval: 0, repeats: false) { [weak self] _ in
                self?.hide()
            }
            RunLoop.main.add(timer, forMode: .common)
            dismissal = timer
        }
    }

    func hide() {
        dismissal?.invalidate()
        dismissal = nil
        panel.orderOut(nil)
    }
}
