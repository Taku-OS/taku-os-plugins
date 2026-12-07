---
name: elements-workspace
description: Detect `kvnloo/elements` (`com.t3tools.t3code.z0live` / `com.t3tools.t3code`), launch it safely on a Taku OS background display (never stealing Display 0 unless explicitly allowed), and open or sync Elements' Orbitals orb config with `app.zer0.z0live`.
---

# Elements Workspace Bridge Skill

Use `scripts/elements.sh` to coordinate [`kvnloo/elements`](https://github.com/kvnloo/elements) with Taku OS while respecting Display 0 ownership.

## Actions

- **Detect installed Elements package** (prefers `com.t3tools.t3code.z0live`, falls back to `com.t3tools.t3code`):
  ```sh
  sh scripts/elements.sh --action detect
  ```
- **Launch Elements on a background agent display** (refuses Display 0 unless `--allow-main-display` is explicitly passed for owner-initiated opens):
  ```sh
  sh scripts/elements.sh --action open --display 4 --route settings/orb
  ```
- **Sync Elements' orb configuration directly to `app.zer0.z0live`** (`z0live.action.SET_ORB_CONFIG`):
  ```sh
  sh scripts/elements.sh --action sync-orb --orb jarvis-orb --theme glass --size 168 --follow-app-theme true
  ```

## Boundaries

- `--display 0` is refused by default so background agents never steal the user's main screen.
- `--route` only accepts safe relative deep-link paths (`[A-Za-z0-9/_-]+`, no `..`, no schemes).
- `--orb`, `--theme`, and `--size` are strictly validated against `@kvnloo/orbitals` allowlists.
