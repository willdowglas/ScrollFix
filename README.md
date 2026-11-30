# ScrollFix

A small macOS menu bar app that keeps the trackpad on natural scrolling while
giving a classic mouse wheel the traditional direction.

From the menu bar icon you can toggle:

- **Natural scrolling**: the system-wide macOS setting, applied immediately
  (the same switch as System Settings › Trackpad/Mouse).
- **Invert mouse scrolling**: inverts *discrete* scroll events (mouse wheels)
  only. *Continuous* events from trackpads and the Magic Mouse are left
  untouched.
- **Launch at login**: registers ScrollFix as a login item.

The menu bar icon is filled while mouse inversion is active.

## Requirements

- macOS 14 Sonoma or later
- Swift 6 toolchain (Xcode 16+ or the Command Line Tools) to build

## Install

```sh
make install        # builds, then copies ScrollFix.app to ~/Applications and launches it
```

On first launch, choose **Grant Accessibility Access…** from the menu and enable ScrollFix under
System Settings › Privacy & Security › Accessibility. Mouse inversion starts as
soon as access is granted; there's no need to relaunch.

## Development

| Command | What it does |
| --- | --- |
| `make test` | Run the unit tests (Swift Testing) |
| `make build` | Debug build of every target |
| `make run` | Build the app bundle and launch it from `dist/` |
| `make app` | Build the signed release bundle `dist/ScrollFix.app` |
| `make dmg` / `make zip` | Package the app for distribution |
| `make notarize` | Notarize and staple the DMG (Developer ID only) |
| `make install` / `make uninstall` | Install to / remove from `~/Applications` |
| `make lint` / `make format` | Check / apply `swift-format` |
| `make reset-permissions` | Forget the Accessibility grant |
| `make clean` | Remove build products |

You can override these variables on any command: `VERSION` (defaults to the
`VERSION` file), `BUILD_NUMBER` (defaults to the commit count), `BUNDLE_ID`,
`SIGN_IDENTITY` (defaults to `-`, ad hoc), `ARCHS` (defaults to
`arm64 x86_64`), `INSTALL_DIR` and `NOTARY_PROFILE`.

```sh
make app ARCHS=arm64
make notarize SIGN_IDENTITY="Developer ID Application: Jane Doe (TEAMID)" NOTARY_PROFILE=scrollfix
```

The package also opens directly in Xcode (`open Package.swift`).

### Project layout

```
Package.swift
Sources/
  ScrollFix/            SwiftUI app: MenuBarExtra scene and menu view
  ScrollFixCore/        Testable logic
    ScrollInverter      Negates the deltas of discrete scroll events
    ScrollEventTap      Session CGEvent tap feeding events to the inverter
    NaturalScrolling    Reads/writes the system natural scrolling setting
    LaunchAtLogin       SMAppService login item registration
    AccessibilityPermission
    AppModel            @Observable state; applies user intents
Tests/ScrollFixCoreTests/  Swift Testing suites with fakes for system services
App/Info.plist          Bundle metadata (LSUIElement menu bar agent)
scripts/bundle-app.sh   Wraps the SwiftPM binary in a signed .app
```

Every system dependency sits behind a protocol, so `AppModel` is tested with
fakes. The tests never change real system settings.

## Notes

- **Accessibility after rebuilding.** With ad hoc signing, every rebuild gets
  a new code signature, and macOS stops honoring the previous Accessibility
  grant even though the switch in System Settings still looks on. Run
  `make reset-permissions` and grant access again, or sign with a stable
  identity (`SIGN_IDENTITY="Apple Development: …"`) to keep the grant.
- **Natural scrolling** is changed through the private `PreferencePanesSupport`
  framework, which is what System Settings uses, so the change applies
  immediately. If a future macOS removes those symbols, ScrollFix falls back to
  writing `com.apple.swipescrolldirection`, which may need a logout to apply.
- **App Sandbox** is not used: event taps that modify events and writes to the
  global preferences domain are not allowed inside the sandbox, so ScrollFix
  can't ship on the Mac App Store.
- Don't run another scroll inverter alongside ScrollFix. Two inversions cancel
  each other out.
