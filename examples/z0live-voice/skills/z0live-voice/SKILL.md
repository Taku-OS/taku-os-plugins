---
name: z0live-voice
description: Inspect and control the standalone z0live voice assistant (`app.zer0.z0live`), switch the system default digital assistant, or update z0live's floating Orbitals orb style.
---

# z0live Voice Assistant Skill

Use `scripts/z0live.sh` to interact with `app.zer0.z0live` through its published Android intent contract and standard Android shell interfaces. Every call emits one machine-readable JSON line.

## Actions

- **Check status** (installed, active `ROLE_ASSISTANT`, battery whitelist):
  ```sh
  sh scripts/z0live.sh --action status
  ```
- **Control a live voice call** (uses `app.zer0.z0live`'s published launcher contract; never bypasses microphone permission):
  ```sh
  sh scripts/z0live.sh --action start
  sh scripts/z0live.sh --action mute
  sh scripts/z0live.sh --action end
  ```
- **Update the floating Orbitals orb style** (validated against `@kvnloo/orbitals` allowlists; sends `z0live.action.SET_ORB_CONFIG`):
  ```sh
  sh scripts/z0live.sh --action set-orb --orb jarvis-orb --theme jarvis --size 168
  ```
- **Switch default digital assistant** (opens Android's official Digital Assistant picker, or sets `ROLE_ASSISTANT` when explicitly requested by the owner):
  ```sh
  sh scripts/z0live.sh --action open-picker
  sh scripts/z0live.sh --action set-default --package app.zer0.z0live
  ```

## Boundaries

- Only `jarvis-orb`, `ice-orb`, and `thinking-orbs` are accepted for `--orb`; only `jarvis`, `talk`, `canvas`, `dash`, `glass`, `terminal`, `paper`, and `synth` are accepted for `--theme`; `--size` is clamped to `96..260` dp.
- Unknown actions, invalid orb/theme names, or missing `app.zer0.z0live` return a structured `{"ok":false,"error":...}` JSON line and exit non-zero instead of guessing.
- Never start a call or change the default assistant without an explicit user request.
