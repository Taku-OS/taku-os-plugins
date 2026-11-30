# Screen owner

**English** · [简体中文](README.zh-CN.md)

Answers one question before the Agent touches the phone: may I act, and on which display?

The rule comes from running agents on a person's own phones: the agent never takes the screen the person is using. Agent work goes on a separate display, and every input first checks who owns the screen. This plugin is the skill form of the `screen-owner` extension in Taku-OS/taku-os (`examples/extensions/screen-owner`), using the same rules.

## One input, one result

```sh
sh examples/screen-owner/scripts/check.sh --display 11 --package com.example.app
```

All arguments are optional: `--display N` (display about to be used), `--package PKG` (app about to be opened), `--person-app PKG` (app the person has on display 0). Result: exactly one line.

```json
{"verdict":"act","displayId":11,"why":"Agent display 11 is active; display 0 stays with the person."}
```

| `verdict` | Meaning |
| --- | --- |
| `act` | Use the active agent display identified by `displayId`. |
| `wait` | The person owns the screen. Do not send input. |
| `unknown` | Something needed is missing or the request is not the agent display. `why` says what. No guess is made. Exit code 3. |

Rules, in order:

1. Display 0 is the person's, so a request for it returns `wait`.
2. If `cmd display` does not list display 0 or fails, the result is `unknown`.
3. A requested display that does not exist is `unknown`.
4. A `--package` already on display 0 returns `wait`, because moving it would take the screen. This check runs even when an agent display is requested.
5. An explicit `--display` gets `act` only if it equals the active agent display; any other display, listed or not, is `unknown`.
6. Without `--display`, the active agent display gets `act`; if there is none, the result is `wait`.

The agent display is the one registered in `/data/local/agentos/virtual-display/display.id` (the file TakuOS uses for `displays.status`). It counts as active only if it is greater than 0 and listed by `cmd display get-displays --ids-only`. Set `SCREEN_OWNER_AGENT_DISPLAY_FILE` to read a different file, for example when testing.

## What it reads

Read-only. It runs `cmd display get-displays --ids-only`, reads the agent display file, and, only if `--package` is given without `--person-app`, reads `dumpsys activity activities` for the top resumed app on display 0. It sends no input, launches no app and changes no display. Declared permission: `authorized-adb-shell-or-on-device-shell`. No root, no network, no dependencies beyond a POSIX shell. If `dumpsys` is not allowed or shows no app, the package rule is skipped, not guessed.

## Limits

- It does not say which display has focus or whether display 0 is awake. Display 0 is treated as the person's by rule, not observed.
- The "package already on display 0" rule only covers the top resumed app of display 0.
- A verdict is a snapshot. Check again right before each input.
- Tested on a stock Android 16 emulator (not a TakuOS ROM) and on the host with fixtures. Not tested on a physical TakuOS phone. Device installation and Agent invocation need separate acceptance.

## Test it

On a device or emulator with `adb`:

```sh
adb push examples/screen-owner/scripts/check.sh /data/local/tmp/check.sh
adb shell sh /data/local/tmp/check.sh --display 0
```

Expected with only display 0: `{"verdict":"wait","displayId":0,"why":"Display 0 is the person's screen. Agent input there would take their focus."}`.

## Credit

Display rule tightened by @programmerguys in Taku-OS/taku-os#89.

Kevin Rajan ([@kvnloo](https://github.com/kvnloo)). Apache-2.0; see LICENSE.
