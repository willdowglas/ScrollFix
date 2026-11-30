<p align="center">
  <img src="docs/images/icon.png" width="128" alt="ScrollFix icon">
</p>

<h1 align="center">ScrollFix</h1>

<p align="center">
  <b>Natural scrolling on your trackpad. Classic scrolling on your mouse. At the same time.</b>
</p>

<p align="center">
  <a href="https://github.com/willdowglas/ScrollFix/releases/latest/download/ScrollFix.dmg"><b>⬇ Download ScrollFix</b></a>
  ·
  <a href="https://github.com/willdowglas/ScrollFix/releases">All releases</a>
</p>

<p align="center">
  <img src="docs/images/demo.gif" width="420" alt="Turning on Natural Scrolling and Invert Mouse Scrolling from the ScrollFix menu">
</p>

macOS uses a single scroll direction for every device. If your fingers like
natural scrolling on the trackpad, your mouse wheel scrolls the "wrong" way,
and the other way round. ScrollFix lives in your menu bar and fixes that: the
trackpad keeps natural scrolling and the mouse wheel scrolls the traditional way.

## Install

1. **[Download ScrollFix.dmg](https://github.com/willdowglas/ScrollFix/releases/latest/download/ScrollFix.dmg)**
   and open it.
2. Drag **ScrollFix** onto the **Applications** folder.
3. Open **ScrollFix** from your Applications folder.

### The first time you open it

ScrollFix is free and isn't signed with a paid Apple developer certificate,
so macOS asks you to confirm once that you trust it:

1. macOS says it couldn't verify ScrollFix. Click **Done**.
2. Open **System Settings › Privacy & Security** and scroll to the bottom.
3. Next to *"ScrollFix" was blocked*, click **Open Anyway**, then confirm
   with your password or Touch ID.

ScrollFix opens and a mouse icon appears in your menu bar. From now on it
opens normally.

## Set up (once)

ScrollFix needs permission to adjust your mouse's scroll events:

1. Click the mouse icon in the menu bar and choose **Grant Accessibility Access…**
2. In System Settings, turn on **ScrollFix**.

That's it. The menu bar icon fills in and the status line turns green:
**Mouse inversion is active**. Once access is granted, those two menu items go away.

## Use

<p align="center">
  <img src="docs/images/menu.png" width="320" alt="The ScrollFix menu">
</p>

Click the mouse icon in the menu bar and flip the switches:

| Switch | What it does |
| --- | --- |
| **Natural Scrolling** | The macOS scroll direction, the same switch as in System Settings › Trackpad. Turn it on for natural trackpad scrolling. |
| **Invert Mouse Scrolling** | Reverses mouse wheels only. Trackpads and the Magic Mouse are left alone. |
| **Launch at Login** | Starts ScrollFix automatically every time you log in. |

The menu stays open while you flip switches, so you can change several at once.
**Restart ScrollFix** quits the app and opens it again.

## Troubleshooting

- **Updating.** Download the new ScrollFix.dmg, quit ScrollFix, and drag the
  new app onto **Applications**, choosing **Replace**.
- **The mouse scrolls the wrong way again after an update.** macOS asks for
  Accessibility access again whenever the app changes. Choose **Grant
  Accessibility Access…** in the menu. If ScrollFix is already switched on in
  System Settings, remove it with the **–** button and add it again, then
  choose **Restart ScrollFix**.
- **Scrolling isn't inverted at all.** Make sure no other scroll-reversing app
  is running. Two inverters cancel each other out.
- **Uninstall.** Quit ScrollFix from its menu and drag it from Applications to
  the Trash. You can also remove it from **System Settings › Privacy &
  Security › Accessibility**.

---

Want to build ScrollFix from source, run the tests or make a release? See the
[development guide](DEVELOPMENT.md).

ScrollFix is free and open source under the [MIT License](LICENSE).
