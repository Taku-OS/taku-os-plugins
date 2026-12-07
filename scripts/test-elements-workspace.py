#!/usr/bin/env python3
"""Host contract tests for examples/elements-workspace/scripts/elements.sh."""
import json
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "examples/elements-workspace/scripts/elements.sh"


def run(args, env=None):
    merged = os.environ.copy()
    if env:
        merged.update(env)
    proc = subprocess.run(["sh", str(SCRIPT), *args], capture_output=True, text=True, env=merged)
    return proc.returncode, json.loads(proc.stdout.strip())


# 1. Detect installed Elements package
rc, data = run(["--action", "detect"], env={"TAKU_MOCK_PACKAGES": "package:com.t3tools.t3code\npackage:com.t3tools.t3code.z0live\n"})
assert rc == 0 and data["installed"] is True and data["package"] == "com.t3tools.t3code.z0live", data

rc, data = run(["--action", "detect"], env={"TAKU_MOCK_PACKAGES": "package:com.example.other\n"})
assert rc == 0 and data["installed"] is False and data["package"] is None, data

# 2. Display-0 safety guard
rc, data = run(["--action", "open", "--display", "0", "--dry-run"])
assert rc != 0 and data["ok"] is False

rc, data = run(["--action", "open", "--display", "0", "--allow-main-display", "--route", "settings/orb", "--dry-run"])
assert rc == 0 and data["displayId"] == 0 and data["uri"] == "t3code://settings/orb", data

rc, data = run(["--action", "open", "--display", "4", "--route", "../escape", "--dry-run"])
assert rc != 0 and data["ok"] is False

# 3. Sync orb config to z0live
rc, data = run(["--action", "sync-orb", "--orb", "jarvis-orb", "--theme", "glass", "--size", "168", "--follow-app-theme", "true", "--dry-run"])
assert rc == 0 and data["target"] == "app.zer0.z0live" and data["theme"] == "glass", data

print("elements-workspace plugin host contract tests passed.")
