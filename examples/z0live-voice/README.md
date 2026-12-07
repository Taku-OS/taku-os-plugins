# z0live Voice Assistant Plugin

Integrates the standalone [`app.zer0.z0live`](https://github.com/kvnloo/lawnchair) always-on floating-orb voice assistant with Taku OS.

## What it does

One command, one JSON line:

- `sh scripts/z0live.sh --action status` — reports whether `app.zer0.z0live` is installed and holds `android.app.role.ASSISTANT`.
- `sh scripts/z0live.sh --action start|mute|end` — sends the published `z0live.action.START` / `MUTE` / `END` launcher contract.
- `sh scripts/z0live.sh --action set-orb --orb jarvis-orb --theme jarvis --size 168` — updates the floating Orbitals orb style via `z0live.action.SET_ORB_CONFIG` with strict allowlist validation.
- `sh scripts/z0live.sh --action open-picker` / `--action set-default --package <pkg>` — opens Android's Digital Assistant picker or updates `ROLE_ASSISTANT`.

## Permissions and boundaries

- Declares `android-shell` only (no network permission, no credential reads).
- Rejects unsupported orb/theme names and out-of-range sizes (`96..260` dp) before touching Android.
- **Verification scope:** host-validated (`validate.py`, `test-package.py`, and `scripts/test-z0live-voice.py` using `--dry-run` and mocked shell responses). Physical Taku Pixel 9 device acceptance is pending.
