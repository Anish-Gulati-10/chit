<p align="center">
  <img src="docs/icon.png" width="128" alt="Chit icon">
</p>

<h1 align="center">Chit</h1>

<p align="center">A handwritten sticky note on your Mac desktop for the small things of the day.</p>

<p align="center">
  <a href="../../releases/latest"><b>Download for Mac</b></a> · macOS 15+ · Apple silicon and Intel
</p>

<table align="center">
  <tr>
    <td align="center"><img src="docs/today.png" width="260" alt="Today's tasks on the note"><br>Today</td>
    <td align="center"><img src="docs/later.png" width="260" alt="Tasks saved for later days"><br>Saved for later</td>
    <td align="center"><img src="docs/history.png" width="260" alt="Ticked tasks from the last 7 days"><br>Last 7 days</td>
  </tr>
</table>

## Why

Some tasks are too small for a task manager and too easy to forget: *call mom*, *pick up flowers*, *message the channel*. They need one place that is always in sight and takes a few seconds to write in.

Chit is that place: one note, no projects, tags, accounts or notifications.

## What it does

| You want to | Do this |
|---|---|
| Add a task | Type and press Return |
| Add from any app | Press **⌃⌥N** (Control-Option-N), type, press Return. Esc cancels |
| Add it for a day | End with `@fri`, `@tomorrow` or `@weekend`, like `call mom @fri` |
| Finish one | Tick its box. It drops to the bottom and stays crossed out for the rest of the day |
| Reorder | Hover, then drag the handle at the end of the task |
| Edit | Click the text, type, press Return |
| Do it on another day | Hover → **⋯** → **Save for…** → a day in the next 7, or the weekend |
| Delete | Hover → **⋯** → **Delete** |
| Pull it back early | Hover → **⋯** → **Bring to today** |
| See what you finished | **history** shows the last 7 days |
| Keep it above other apps | Click the pin. Click again to send it back to the desktop |
| Move the note | Drag the date or the paper's edges |
| Quit, or toggle open-at-login | Right-click beside the date |

## How days work

- An unticked task stays on the note until you tick it.
- A task saved for a day waits under **for later**, then appears on that day. It stays until ticked.
- A weekend task shows on Saturday and Sunday. If you miss it, it comes back the next Saturday.
- There are no pop-ups. A task appearing on the note is the reminder.

## Install

1. Download `Chit-1.1.0.dmg` from the [latest release](../../releases/latest) and open it.
2. Drag **Chit** into Applications, then open it from there.
3. The app is not notarized by Apple, so the first launch is blocked. Open **System Settings → Privacy & Security** and click **Open Anyway**.

On first launch Chit adds itself to your login items.

## Build from source

Needs Xcode or its command line tools.

```bash
./build.sh
```

```bash
open build/Chit.app
```

To pack the installer (`build/Chit-<version>.dmg`):

```bash
./dmg.sh
```

Written in Swift with SwiftUI and AppKit. No third-party dependencies.

## Your data

Everything stays on your Mac, in `~/Library/Application Support/StickyTodo/tasks.json`. Nothing is sent anywhere. If the file cannot be read, a `.broken-…` copy is kept beside it before a new one is written.

## Uninstall

1. Right-click beside the date → **Don't open at login**, then **Quit Chit**.
2. Delete Chit.app.
3. Delete `~/Library/Application Support/StickyTodo` to remove your tasks too.

## Code

| File | Contents |
|---|---|
| `main.swift` | The note, its window and the app |
| `Store.swift` | Tasks, day rules, saving |
| `Test.swift` | Checks for `Store.swift`, run by `build.sh` |
| `icon.swift` | Draws the icon. Run `swift icon.swift && iconutil -c icns build/Chit.iconset -o AppIcon.icns` |

## License

[MIT](LICENSE)

## Website

Live at https://anish-gulati-10.github.io/chit/. A Next.js page in `website/`, deployed by GitHub Actions on every push that changes it.

```bash
npm --prefix website install
```

```bash
npm --prefix website run dev
```
