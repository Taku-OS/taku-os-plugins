# Elements Workspace Bridge Plugin

Integrates the [`kvnloo/elements`](https://github.com/kvnloo/elements) mobile workspace (`com.t3tools.t3code.z0live` / `com.t3tools.t3code`) with Taku OS.

## What it does

- `sh scripts/elements.sh --action detect` — detects which Elements Android package is installed.
- `sh scripts/elements.sh --action open --display 4 --route settings/orb` — launches Elements onto an explicit background display (refusing Display 0 unless `--allow-main-display` is explicitly set).
- `sh scripts/elements.sh --action sync-orb --orb jarvis-orb --theme glass --size 168 --follow-app-theme true` — syncs Elements' validated Orbitals orb configuration straight to `app.zer0.z0live`.

## Permissions and boundaries

- Declares `android-shell` only; zero network calls.
- Refuses implicit or unapproved Display 0 launches so background agents never steal the user's screen.
- **Verification scope:** host-validated (`validate.py`, `test-package.py`, and `scripts/test-elements-workspace.py`). Physical Taku Pixel 9 acceptance is pending.
