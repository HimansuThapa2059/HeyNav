import AppKit

/// Holds the popover where it was opened. Attached to the menu bar item itself, it jumps to the
/// screen's edge if it changes height after a full-screen app has hidden the menu bar.
final class PopoverAnchor {
    private let window: NSWindow

    init() {
        window = NSWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.isOpaque = false
        window.backgroundColor = .clear
        window.ignoresMouseEvents = true
        window.level = .statusBar
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    }

    func show(_ popover: NSPopover, below button: NSStatusBarButton) {
        guard let buttonWindow = button.window, let view = window.contentView else { return }
        window.setFrame(buttonWindow.convertToScreen(button.convert(button.bounds, to: nil)), display: false)
        window.orderFrontRegardless()
        popover.show(relativeTo: view.bounds, of: view, preferredEdge: .minY)
    }

    func hide() {
        window.orderOut(nil)
    }
}
