import ScrollFixCore
import SwiftUI

struct MenuContentView: View {
    let model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ScrollFix")
                .font(.headline)

            if !model.isAccessibilityGranted {
                AccessibilityBanner(model: model)
            }

            SettingToggle(
                title: "Natural scrolling",
                subtitle: "The system-wide macOS setting, for trackpads and mice.",
                isOn: Binding(
                    get: { model.isNaturalScrollingEnabled },
                    set: { model.setNaturalScrollingEnabled($0) }
                )
            )

            SettingToggle(
                title: "Invert mouse scrolling",
                subtitle: "Only affects mouse wheels; the trackpad is left untouched.",
                isOn: Binding(
                    get: { model.isMouseInversionEnabled },
                    set: { model.setMouseInversionEnabled($0) }
                )
            )

            SettingToggle(
                title: "Launch at login",
                subtitle: "Start ScrollFix automatically when you log in.",
                isOn: Binding(
                    get: { model.isLaunchAtLoginEnabled },
                    set: { model.setLaunchAtLoginEnabled($0) }
                )
            )

            if model.launchAtLoginStatus == .requiresApproval {
                HStack {
                    Text("Allow ScrollFix in Login Items to finish.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Open Login Items") { model.openLoginItemsSettings() }
                        .controlSize(.small)
                }
            }

            if let errorMessage = model.errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            HStack {
                Text(appVersion)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Quit ScrollFix") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q")
            }
        }
        .padding(16)
        .frame(width: 320)
        .onAppear { model.refresh() }
        // Fires every time the menu window opens, so the switches never show stale values.
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            model.refresh()
        }
        .onReceive(naturalScrollingChanges) { _ in
            model.refresh()
        }
    }

    private var naturalScrollingChanges: NotificationCenter.Publisher {
        DistributedNotificationCenter.default().publisher(for: SystemNaturalScrolling.didChangeNotification)
    }

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        return version.map { "Version \($0)" } ?? "Development build"
    }
}

private struct SettingToggle: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
    }
}

private struct AccessibilityBanner: View {
    let model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Accessibility access needed", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.orange)
            Text("ScrollFix needs Accessibility permission to invert mouse scrolling.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Button("Grant Access") { model.requestAccessibilityAccess() }
                Button("Open Settings") { model.openAccessibilitySettings() }
            }
            .controlSize(.small)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
    }
}
