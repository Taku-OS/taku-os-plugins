---
name: orbitals-visualizer
description: Map Taku OS multi-agent tasks into `@kvnloo/orbitals` Blackboard JSON and AODL Orchestration Elements, and configure any floating Orbitals orb host (`app.zer0.z0live`).
---

# Orbitals Visualizer Skill

Use `scripts/orbitals.sh` to bridge Taku OS agent state with [`@kvnloo/orbitals`](https://github.com/kvnloo/orbitals) (`dist/orb-stage.html`, 3 orb families, 8 themes, and the 16 AODL Orchestration Elements plus fail-closed `unknown`).

## Actions

- **List supported orbs, themes, and AODL elements**:
  ```sh
  sh scripts/orbitals.sh --action catalog
  ```
- **Build an Orbitals Blackboard + AODL element frame from lane states** (deterministic JSON accepted directly by `mountLanesPanel` / `window.Z0Orb.setLanes`):
  ```sh
  sh scripts/orbitals.sh --action blackboard --topology parallel --epoch 2 --lanes "fast-1:thinking,large-1:answered"
  ```
- **Push orb config to a floating orb host** (`z0live.action.SET_ORB_CONFIG` — enforces GUI parity so both Elements and the Taku Agent edit the same validated config):
  ```sh
  sh scripts/orbitals.sh --action push-orb --orb jarvis-orb --theme jarvis --size 168
  ```

## Boundaries

- Unknown AODL topologies fail closed to `unknown` (`00`) rather than guessing.
- Only allowlisted `@kvnloo/orbitals` orb families (`jarvis-orb`, `ice-orb`, `thinking-orbs`), themes (`jarvis`, `talk`, `canvas`, `dash`, `glass`, `terminal`, `paper`, `synth`), and sizes (`96..260` dp) are accepted.
