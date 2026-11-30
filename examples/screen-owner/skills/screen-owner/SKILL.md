---
name: screen-owner
description: Before sending any input to the phone, check whether the Agent may act and on which display. Use when the Agent is about to tap, type or open an app and the person may be using the screen.
---

The person owns display 0. The Agent works on its own agent display and never takes the screen the person is using.

Before each input, run `scripts/check.sh` from this plugin (path relative to the plugin root, in a shell on the phone or through `adb shell`). All arguments are optional:

```sh
sh scripts/check.sh [--display N] [--package PKG] [--person-app PKG]
```

- `--display N`: the display you are about to use.
- `--package PKG`: the app you are about to open.
- `--person-app PKG`: the app the person is on display 0, if you already know it. If you give `--package` without it, the script tries to read it from `dumpsys activity activities`.

It prints exactly one line, for example `{"verdict":"act","displayId":11,"why":"..."}`. Act on `verdict` only:

- `act`: send input to `displayId`, and only there.
- `wait`: the person owns the screen. Send no input; check again later.
- `unknown`: something needed is missing or the request is not the agent display. `why` says what. Do not guess and do not send input.

Exit code is 0 for `act` and `wait`, 3 for `unknown`. The verdict is a snapshot: run the check again right before each input. The script sends no input, launches no app and changes no display.
