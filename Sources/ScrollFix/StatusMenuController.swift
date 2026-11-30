import AppKit
import Observation
import ScrollFixCore

/// Owns the menu bar icon and its menu, and keeps both in sync with the model.
@MainActor
final class StatusMenuController: NSObject, NSMenuDelegate {
    private let model: AppModel
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()

    private let statusRow = NSMenuItem()
    private let grantAccessItem = NSMenuItem(
        title: "Grant Accessibility Access…", action: #selector(grantAccess), keyEquivalent: "")
    private let openAccessibilityItem = NSMenuItem(
        title: "Open Accessibility Settings…", action: #selector(openAccessibilitySettings), keyEquivalent: "")
    private let naturalScrollingRow = SwitchMenuItemView(
        title: "Natural Scrolling", subtitle: "Content tracks finger movement")
    private let mouseInversionRow = SwitchMenuItemView(
        title: "Invert Mouse Scrolling", subtitle: "Mouse wheels only, not the trackpad")
    private let launchAtLoginRow = SwitchMenuItemView(
        title: "Launch at Login", subtitle: "Start ScrollFix when you log in")
    private let approveLoginItem = NSMenuItem(
        title: "Approve in Login Items…", action: #selector(openLoginItems), keyEquivalent: "")
    private let errorItem = NSMenuItem()

    init(model: AppModel) {
        self.model = model
        super.init()
        buildMenu()
        statusItem.menu = menu
        observeModel()
    }

    private func buildMenu() {
        menu.delegate = self
        menu.autoenablesItems = false
        // The switch rows have no checkmarks, so standard items line up with them.
        menu.showsStateColumn = false

        statusRow.isEnabled = false
        errorItem.isEnabled = false

        naturalScrollingRow.onChange = { [weak self] isOn in
            self?.model.setNaturalScrollingEnabled(isOn)
            self?.render()
        }
        mouseInversionRow.onChange = { [weak self] isOn in
            self?.model.setMouseInversionEnabled(isOn)
            self?.render()
        }
        launchAtLoginRow.onChange = { [weak self] isOn in
            self?.model.setLaunchAtLoginEnabled(isOn)
            self?.render()
        }

        let restartItem = NSMenuItem(title: "Restart ScrollFix", action: #selector(restart), keyEquivalent: "r")
        let quitItem = NSMenuItem(title: "Quit ScrollFix", action: #selector(quit), keyEquivalent: "q")
        let aboutItem = NSMenuItem(title: "About ScrollFix", action: #selector(showAbout), keyEquivalent: "")

        let items: [NSMenuItem] = [
            statusRow,
            grantAccessItem,
            openAccessibilityItem,
            .separator(),
            .view(naturalScrollingRow),
            .view(mouseInversionRow),
            .separator(),
            .view(launchAtLoginRow),
            approveLoginItem,
            errorItem,
            .separator(),
            aboutItem,
            restartItem,
            quitItem,
        ]
        for item in items {
            if item.action != nil { item.target = self }
            menu.addItem(item)
        }
    }

    /// Re-renders whenever a model property read by `render()` changes.
    private func observeModel() {
        withObservationTracking {
            render()
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in self?.observeModel() }
        }
    }

    private func render() {
        let status = model.inversionStatus
        statusRow.title = status.title
        statusRow.image = .statusDot(StatusTone(status))

        // Once Accessibility is granted there is nothing to do, so the
        // shortcuts disappear; they come back if the permission is revoked.
        grantAccessItem.isHidden = model.isAccessibilityGranted
        openAccessibilityItem.isHidden = model.isAccessibilityGranted

        naturalScrollingRow.isOn = model.isNaturalScrollingEnabled
        mouseInversionRow.isOn = model.isMouseInversionEnabled
        launchAtLoginRow.isOn = model.isLaunchAtLoginEnabled
        approveLoginItem.isHidden = model.launchAtLoginStatus != .requiresApproval

        errorItem.title = model.errorMessage ?? ""
        errorItem.isHidden = model.errorMessage == nil

        let symbol = model.isMouseInversionActive ? "computermouse.fill" : "computermouse"
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "ScrollFix")
        image?.isTemplate = true
        statusItem.button?.image = image
    }

    // MARK: NSMenuDelegate

    /// Reads the system state again right before the menu appears, so it
    /// never shows stale values (e.g. after a change in System Settings).
    func menuNeedsUpdate(_ menu: NSMenu) {
        model.refresh()
        render()
    }

    // MARK: Actions

    @objc private func grantAccess() { model.requestAccessibilityAccess() }

    @objc private func openAccessibilitySettings() { model.openAccessibilitySettings() }

    @objc private func openLoginItems() { model.openLoginItemsSettings() }

    @objc private func showAbout() {
        NSApplication.shared.activate()
        NSApplication.shared.orderFrontStandardAboutPanel(nil)
    }

    @objc private func restart() {
        do {
            try AppRelauncher.relaunch()
        } catch {
            NSApplication.shared.activate()
            let alert = NSAlert(error: error)
            alert.messageText = "ScrollFix couldn't restart"
            alert.runModal()
        }
    }

    @objc private func quit() { NSApplication.shared.terminate(nil) }

    // MARK: Demo recording

    /// Runs a command from `DemoCommandChannel`. Unknown commands are ignored.
    func performDemoCommand(_ command: String) {
        switch command {
        case "open":
            // Opening blocks in menu tracking until the menu closes, so do it
            // after the current command has returned.
            DispatchQueue.main.async { [statusItem] in statusItem.button?.performClick(nil) }
        case "close":
            menu.cancelTracking()
        case "toggle natural":
            naturalScrollingRow.simulateClick()
        case "toggle invert":
            mouseInversionRow.simulateClick()
        case "toggle login":
            launchAtLoginRow.simulateClick()
        default:
            break
        }
    }
}

extension NSMenuItem {
    /// A menu item that shows a custom view instead of a title.
    fileprivate static func view(_ view: NSView) -> NSMenuItem {
        let item = NSMenuItem()
        item.view = view
        return item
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
