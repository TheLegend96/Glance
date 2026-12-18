<p align="center">
  <img src="docs/images/app-icon.png" width="128" height="128" alt="Window Switcher" />
</p>

<h1 align="center">Glance for macOS</h1>

<p align="center">
  <strong>A Mac utility tool for power users.</strong><br>
  Capture, frame, scroll-stitch, extract text, and jump straight to any open window — all offline on your Mac.
</p>

<p align="center">
  <a href="https://github.com/TheLegend96/Glance/releases/latest">
    <img src="https://img.shields.io/github/v/release/TheLegend96/Glance?color=0A84FF&label=Download%20for%20Mac" alt="Download Latest Release" />
  </a>
  <img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?logo=apple" alt="macOS 14+" />
  <img src="https://img.shields.io/badge/Apple%20Silicon-Native-0A84FF" alt="Apple Silicon" />
  <img src="https://img.shields.io/badge/License-MIT-6E6E73" alt="MIT License" />
</p>

<p align="center">
  <img src="docs/images/switcher-hero.png" width="880" alt="Window Switcher HUD showing live window previews over a macOS desktop" />
</p>

---

## Why Window Switcher

When you press `Command + Tab` on a Mac, it switches between entire applications rather than individual windows. If you have several browser windows or documents open at once, macOS stacks them together.

Window Switcher lets you step directly to the exact window you want:

- **Switch window by window**: See every open window across your desktop or current Space in one place.
- **Live window previews**: View real-time thumbnails so you can spot the right document or page before switching.
- **Type to filter**: Start typing the name of an app or window title while the switcher is open to narrow down instantly.
- **Close windows on the spot**: Press `W` while highlighting any window to close it cleanly without switching to it first.
- **Built-in Screenshot Studio & Text Grab**: Snap any window or screen region, wrap it with a macOS wallpaper backdrop, hide sensitive areas, or copy text straight out of images and videos.
- **Private and offline**: Everything stays on your Mac. No accounts, no subscriptions, and zero network tracking.

---

## Four Ways to Switch

Choose the layout that fits your workflow in **Preferences → Appearance**. Switch between full live previews, a clean `Command + Tab` icon bar, compact cards, or a scannable list.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/images/switcher-compact-cards.png" width="420" alt="Compact Cards Mode" /><br>
      <sub><strong>Compact Cards</strong> — crisp app icons paired with window titles</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/images/switcher-app-icons.png" width="420" alt="App Icons Mode" /><br>
      <sub><strong>App Icons</strong> — familiar macOS Command-Tab dock feel</sub>
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="docs/images/switcher-window-titles.png" width="460" alt="Window Titles Mode" /><br>
      <sub><strong>Window Titles</strong> — compact, searchable list for heavy multitasking</sub>
    </td>
  </tr>
</table>

---

## Installation

Because Window Switcher is free and open-source outside the Mac App Store, macOS asks you to approve it once on first launch. The visual guide below walks through all four steps:

<p align="center">
  <img src="docs/images/install-guide.png" width="880" alt="4-step macOS installation guide: drag to Applications, click Done, Open Anyway in Privacy & Security, and turn on Accessibility and Screen Recording switches" />
</p>

1. **[Download Glance (WindowSwitcher.dmg)](https://github.com/TheLegend96/Glance/releases/latest)**, open it, drag **WindowSwitcher.app** into **Applications**, and double-click it to launch.
2. When macOS says it could not verify the app, click **`Done`** *(do not click Move to Trash)*.
3. Open **System Settings → Privacy & Security**, scroll down to **Security**, click **`Open Anyway`**, and confirm with Touch ID or your Mac password.
4. Still in **System Settings → Privacy & Security**, turn on the **WindowSwitcher** switch under both:
   - **Accessibility** *(needed for global shortcuts and switching windows)*
   - **Screen Recording** *(needed to show live window previews and capture screenshots — click **Quit & Reopen** if macOS prompts)*

<details>
<summary>Alternative: 1-line Terminal install & Homebrew</summary>

Install automatically into `/Applications`:
```bash
curl -fsSL https://raw.githubusercontent.com/TheLegend96/Glance/main/install-app.sh | bash
```

Or clear Gatekeeper quarantine manually after dragging the app:
```bash
xattr -cr /Applications/WindowSwitcher.app
```

</details>

---

## Capture, Frame & Copy Text

Press `⌥ Option + S` to freeze your screen and capture any area or single window cleanly with a native shadow — or press `⌥ Option + W` to drag over any image, video, or window and copy the text inside it straight to your clipboard.

<p align="center">
  <img src="docs/images/designer-studio.png" width="860" alt="Window Switcher Screenshot & Backdrop Studio showing macOS wallpaper backdrops" />
</p>

- **Backdrops & Mac Wallpapers**: Wrap any capture in curated macOS wallpapers, gradients, solid colors, or animated GIF loops without halo edges around windows.
- **Annotate & Redact**: Highlight with **Spotlight (`S`)**, hide sensitive info with **Blur (`B`)**, mark steps (`N`), draw arrows (`A`), crop (`K`), or **Grab Text (`G`)** from a chosen box.
- **Trackpad-Ready Canvas**: Pan smoothly with two fingers or the **Hand tool (`H`)**, pinch to zoom, and copy, save, or pin captures on top of other windows.

---

## Everyday Shortcuts

| What you want to do | Shortcut |
| :--- | :--- |
| Switch to the next window | Hold `⌥ Option` (or `⌘ Command`) and tap `Tab` |
| Switch to the previous window | Add `⇧ Shift` + `Tab` |
| Open the highlighted window | Release `⌥ Option` / `⌘ Command` |
| Search while switching | Start typing any app or title |
| Close the highlighted window | Press `W` |
| Capture an area or window | `⌥ Option + S` *(or active window `⌥ Option + ⇧ Shift + S`)* |
| Copy text from anywhere on screen | `⌥ Option + W` |
| Cancel without switching | Press `Esc` |

---

## Designed for macOS

Fine-tune shortcuts, glass translucency, card sizing, app exclusions, and automatic updates directly inside **Preferences**.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/images/settings-appearance.png" width="430" alt="Appearance Settings" />
    </td>
    <td align="center" width="50%">
      <img src="docs/images/settings-controls.png" width="430" alt="Switcher Trigger & Scope Settings" />
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/images/settings-screenshots.png" width="430" alt="Screenshot & Text Capture Shortcuts" />
    </td>
    <td align="center" width="50%">
      <img src="docs/images/settings-general.png" width="430" alt="General Settings & In-App Updates" />
    </td>
  </tr>
</table>

---

<details>
<summary>For Developers: Building from Source (macOS 14+ / Apple Silicon)</summary>

Requires Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/TheLegend96/Glance.git
cd Glance
./build.sh
./install.sh
```

Create a distributable `.dmg` installer:
```bash
./create_dmg.sh
```

</details>

## License

Window Switcher is open-source under the MIT License.
