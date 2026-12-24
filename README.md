# Chit

A handwritten sticky note on your Mac desktop for the small things of the day.

## Why

Some tasks are too small for a task manager and too easy to forget: *call mom*, *pick up flowers*, *message the channel*. They need one place that is always in sight and takes a few seconds to write in.

Chit is that place: one note, no projects, tags, accounts or notifications.

## What it does

| You want to | Do this |
|---|---|
| Add a task | Type and press Return |
| Finish one | Tick its box. It stays crossed out for the rest of the day |
| Reorder | Drag the task |
| Edit or delete | Right-click the task |
| Do it on another day | Right-click → **Save for…** → a day in the next 7, or the weekend |
| Pull it back early | Right-click → **Bring to today** |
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

Needs macOS 15 or later and Xcode (or its command line tools).

```bash
./build.sh
```

```bash
open build/Chit.app
```

On first launch Chit adds itself to your login items. If you move the folder, turn open-at-login off and on again.

## Your data

Everything stays on your Mac, in `~/Library/Application Support/StickyTodo/tasks.json`. Nothing is sent anywhere. If the file cannot be read, a `.broken-…` copy is kept beside it before a new one is written.

## Uninstall

1. Right-click beside the date → **Don't open at login**, then **Quit Chit**.
2. Delete this folder.
3. Delete `~/Library/Application Support/StickyTodo` to remove your tasks too.

## Code

| File | Contents |
|---|---|
| `main.swift` | The note, its window and the app |
| `Store.swift` | Tasks, day rules, saving |
| `Test.swift` | Checks for `Store.swift`, run by `build.sh` |
| `icon.swift` | Draws the icon. Run `swift icon.swift && iconutil -c icns build/Chit.iconset -o AppIcon.icns` |
