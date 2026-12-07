#!/usr/bin/env python3
"""Host contract tests for examples/orbitals-visualizer/scripts/orbitals.sh."""
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "examples/orbitals-visualizer/scripts/orbitals.sh"


def run(args):
    proc = subprocess.run(["sh", str(SCRIPT), *args], capture_output=True, text=True)
    return proc.returncode, json.loads(proc.stdout.strip())


# 1. Catalog exposes 3 orbs, 8 themes, 17 elements (16 AODL + unknown)
rc, data = run(["--action", "catalog"])
assert rc == 0 and len(data["orbs"]) == 3 and len(data["themes"]) == 8 and len(data["elements"]) == 17, data

# 2. Blackboard builds deterministic lane JSON and fails closed on unknown topology
rc, data = run(["--action", "blackboard", "--topology", "parallel", "--epoch", "3", "--lanes", "fast-1:thinking,large-1:answered"])
assert rc == 0 and data["element"] == "parallel" and data["blackboard"] == {
    "epoch": 3,
    "entries": [],
    "lanes": {"fast-1": "thinking", "large-1": "answered"},
}, data

rc, data = run(["--action", "blackboard", "--topology", "made-up-graph"])
assert rc == 0 and data["element"] == "unknown", data

rc, data = run(["--action", "blackboard", "--lanes", "fast-1:bogus_state"])
assert rc != 0 and data["ok"] is False

# 3. Push-orb validates allowlists cleanly
rc, data = run(["--action", "push-orb", "--orb", "thinking-orbs", "--theme", "synth", "--size", "140", "--dry-run"])
assert rc == 0 and data["config"] == {"orb": "thinking-orbs", "theme": "synth", "sizeDp": 140}, data

rc, data = run(["--action", "push-orb", "--orb", "custom-script", "--dry-run"])
assert rc != 0 and data["ok"] is False

print("orbitals-visualizer plugin host contract tests passed.")
