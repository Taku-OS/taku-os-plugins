#!/usr/bin/env python3
"""Host contract tests for examples/z0live-voice/scripts/z0live.sh."""
import json
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "examples/z0live-voice/scripts/z0live.sh"


def run(args, env=None):
    merged = os.environ.copy()
    if env:
        merged.update(env)
    proc = subprocess.run(["sh", str(SCRIPT), *args], capture_output=True, text=True, env=merged)
    return proc.returncode, json.loads(proc.stdout.strip())


# 1. Valid voice call controls (dry-run)
for act, want_intent in [("start", "z0live.action.START"), ("mute", "z0live.action.MUTE"), ("end", "z0live.action.END")]:
    rc, data = run(["--action", act, "--dry-run"])
    assert rc == 0 and data["ok"] is True and data["intent"] == want_intent, (rc, data)

# 2. Valid floating orb configuration
rc, data = run(["--action", "set-orb", "--orb", "ice-orb", "--theme", "glass", "--size", "180", "--follow-app-theme", "true", "--dry-run"])
assert rc == 0 and data == {
    "ok": True,
    "action": "set-orb",
    "package": "app.zer0.z0live",
    "orb": "ice-orb",
    "theme": "glass",
    "sizeDp": 180,
    "followAppTheme": True,
    "dryRun": True,
}, data

# 3. Allowlist rejections
rc, data = run(["--action", "set-orb", "--orb", "evil", "--dry-run"])
assert rc != 0 and data["ok"] is False

rc, data = run(["--action", "set-orb", "--orb", "jarvis-orb", "--theme", "neon", "--dry-run"])
assert rc != 0 and data["ok"] is False

rc, data = run(["--action", "set-orb", "--size", "42", "--dry-run"])
assert rc != 0 and data["ok"] is False

# 4. Default assistant picker & role switch
rc, data = run(["--action", "open-picker", "--dry-run"])
assert rc == 0 and data["intent"] == "android.settings.VOICE_INPUT_SETTINGS"

rc, data = run(["--action", "set-default", "--package", "app.zer0.z0live", "--dry-run"])
assert rc == 0 and data["package"] == "app.zer0.z0live"

rc, data = run(["--action", "set-default", "--package", "bad;rm", "--dry-run"])
assert rc != 0 and data["ok"] is False

# 5. Mocked status readback
mock = json.dumps({"ok": True, "action": "status", "available": True, "installed": True, "isDefaultAssistant": True, "defaultAssistant": "app.zer0.z0live"})
rc, data = run(["--action", "status"], env={"TAKU_MOCK_STATUS": mock})
assert rc == 0 and data["isDefaultAssistant"] is True

print("z0live-voice plugin host contract tests passed.")
