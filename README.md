<p align="center">
  <img src="docs/images/icon.png" width="128" alt="ScrollFix icon">
</p>

<h1 align="center">ScrollFix</h1>

<p align="center">
  <b>Natural scrolling on your trackpad. Classic scrolling on your mouse. At the same time.</b>
</p>

<p align="center">
  <img src="docs/images/demo.gif" width="420" alt="Turning on Natural Scrolling and Invert Mouse Scrolling from the ScrollFix menu">
</p>

macOS uses a single scroll direction for every device. If your fingers like
natural scrolling on the trackpad, your mouse wheel scrolls the "wrong" way,
and the other way round. ScrollFix lives in your menu bar and fixes that: the
trackpad keeps natural scrolling and the mouse wheel scrolls the traditional way.

## Install

1. Download or clone this repository.
2. Open **Terminal** in the project folder and run:

   ```sh
   make install
   ```

   If macOS offers to install the command line developer tools, click
   **Install**, then run the command again.
3. ScrollFix opens and a mouse icon appears in your menu bar.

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

- **The mouse scrolls the wrong way again after an update.** macOS asks for
  Accessibility access again whenever the app changes. Choose **Grant
  Accessibility Access…** in the menu. If ScrollFix is already switched on in
  System Settings, remove it with the **–** button and add it again, then
  choose **Restart ScrollFix**.
- **Scrolling isn't inverted at all.** Make sure no other scroll-reversing app
  is running. Two inverters cancel each other out.
- **Uninstall.** Run `make uninstall` in the project folder, or quit ScrollFix
  and drag it to the Trash from the Applications folder inside your home folder.

---

Want to build, test or package ScrollFix yourself? See the
[development guide](DEVELOPMENT.md).
