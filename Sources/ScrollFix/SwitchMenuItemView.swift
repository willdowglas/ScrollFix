import AppKit

/// A menu row in the style of System Settings: a title, a short explanation
/// underneath and a switch on the right. Clicking anywhere on the row flips the
/// switch, and the menu stays open so several settings can be changed in a row.
@MainActor
final class SwitchMenuItemView: NSView {
    /// Distance from the menu edge to the text, matching the standard items
    /// of a menu without a state column.
    static let leadingInset: CGFloat = 16
    /// Distance from the switch to the menu edge, matching key equivalents.
    static let trailingInset: CGFloat = 14
    static let width: CGFloat = 300

    /// Called with the new value when the user flips the switch.
    var onChange: ((Bool) -> Void)?

    var isOn: Bool {
        get { toggle.state == .on }
        set { toggle.state = newValue ? .on : .off }
    }

    private let titleLabel: NSTextField
    private let subtitleLabel: NSTextField
    private let toggle = NSSwitch()

    init(title: String, subtitle: String) {
        titleLabel = NSTextField(labelWithString: title)
        subtitleLabel = NSTextField(labelWithString: subtitle)
        super.init(frame: NSRect(x: 0, y: 0, width: Self.width, height: 44))
        autoresizingMask = [.width]

        titleLabel.font = .menuFont(ofSize: 0)
        titleLabel.textColor = .labelColor
        subtitleLabel.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        subtitleLabel.textColor = .secondaryLabelColor
        for label in [titleLabel, subtitleLabel] {
            label.lineBreakMode = .byTruncatingTail
            label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            label.setAccessibilityElement(false)
        }

        toggle.controlSize = .small
        toggle.target = self
        toggle.action = #selector(switchChanged)
        toggle.setAccessibilityLabel(title)
        toggle.setAccessibilityHelp(subtitle)

        let labels = NSStackView(views: [titleLabel, subtitleLabel])
        labels.orientation = .vertical
        labels.alignment = .leading
        labels.spacing = 1

        for view in [labels, toggle] as [NSView] {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
        NSLayoutConstraint.activate([
            labels.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Self.leadingInset),
            labels.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            labels.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            labels.trailingAnchor.constraint(lessThanOrEqualTo: toggle.leadingAnchor, constant: -12),
            toggle.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Self.trailingInset),
            toggle.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
        frame.size.height = fittingSize.height
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    /// Clicks on the labels flip the switch too, like a row in System Settings.
    override func mouseUp(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        guard bounds.contains(point), !toggle.frame.contains(point) else { return }
        isOn.toggle()
        switchChanged()
    }

    /// Flips the switch with its animation, as a click would.
    func simulateClick() {
        toggle.performClick(nil)
    }

    @objc private func switchChanged() {
        onChange?(isOn)
    }
}
