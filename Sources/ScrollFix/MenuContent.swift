import AppKit
import ScrollFixCore
import SwiftUI

/// The contents of the native menu shown from the menu bar icon.
struct MenuContent: View {
    let model: AppModel

    var body: some View {
        Button {
        } label: {
            Label {
                Text(model.inversionStatus.title)
            } icon: {
                Image(nsImage: .statusDot(StatusTone(model.inversionStatus)))
            }
        }
        .disabled(true)

        if !model.isAccessibilityGranted {
            Button("Grant Accessibility Access…") { model.requestAccessibilityAccess() }
            Button("Open Accessibility Settings…") { model.openAccessibilitySettings() }
        }

        Divider()

        Toggle(
            "Natural Scrolling",
            isOn: Binding(get: { model.isNaturalScrollingEnabled }, set: { model.setNaturalScrollingEnabled($0) }))
        Toggle(
            "Invert Mouse Scrolling",
            isOn: Binding(get: { model.isMouseInversionEnabled }, set: { model.setMouseInversionEnabled($0) }))

        Divider()

        Toggle(
            "Launch at Login",
            isOn: Binding(get: { model.isLaunchAtLoginEnabled }, set: { model.setLaunchAtLoginEnabled($0) }))
        if model.launchAtLoginStatus == .requiresApproval {
            Button("Approve in Login Items…") { model.openLoginItemsSettings() }
        }
        if let errorMessage = model.errorMessage {
            Text(errorMessage)
        }

        Divider()

        Button("About ScrollFix") {
            NSApplication.shared.activate()
            NSApplication.shared.orderFrontStandardAboutPanel(nil)
        }
        Button("Quit ScrollFix") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}

/// The colour of the status dot, kept Sendable so it can be used while drawing.
enum StatusTone: Sendable {
    case good, warning, neutral

    init(_ status: InversionStatus) {
        switch status {
        case .active: self = .good
        case .needsAccessibility, .unavailable: self = .warning
        case .off: self = .neutral
        }
    }
}

extension NSImage {
    /// A small coloured dot. Not a template image, so menus keep its colour.
    static func statusDot(_ tone: StatusTone) -> NSImage {
        let image = NSImage(size: NSSize(width: 12, height: 12), flipped: false) { rect in
            let color: NSColor =
                switch tone {
                case .good: .systemGreen
                case .warning: .systemOrange
                case .neutral: .systemGray
                }
            color.setFill()
            NSBezierPath(ovalIn: rect.insetBy(dx: 1.5, dy: 1.5)).fill()
            return true
        }
        image.isTemplate = false
        return image
    }
}
