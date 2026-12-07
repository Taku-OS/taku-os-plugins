# Orbitals Visualizer Plugin

Integrates [`@kvnloo/orbitals`](https://github.com/kvnloo/orbitals) (AODL Orchestration Elements and Voice Lanes floating orb) with Taku OS.

## What it does

- `sh scripts/orbitals.sh --action catalog` — prints supported orb families, themes, and AODL element IDs.
- `sh scripts/orbitals.sh --action blackboard --topology parallel --epoch 2 --lanes "fast-1:thinking,large-1:answered"` — builds a deterministic `@kvnloo/orbitals` Blackboard + AODL element frame (unknown topologies fail closed to `unknown`).
- `sh scripts/orbitals.sh --action push-orb --orb jarvis-orb --theme jarvis --size 168` — broadcasts validated orb configuration (`z0live.action.SET_ORB_CONFIG`) to a floating orb host.

## Permissions and boundaries

- Declares `android-shell` only; zero network calls.
- **Verification scope:** host-validated (`validate.py`, `test-package.py`, and `scripts/test-orbitals-visualizer.py`). Physical Taku Pixel 9 acceptance is pending.
