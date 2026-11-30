#!/usr/bin/env python3
"""Host-only test for examples/screen-owner: fake `cmd` and `dumpsys` on PATH, no device needed."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
script = root / 'examples/screen-owner/scripts/check.sh'

FAKE_CMD = '''#!/bin/sh
[ "$FAKE_CMD_FAIL" = 1 ] && exit 1
printf '%s\\n' "$FAKE_DISPLAYS"
'''
FAKE_DUMPSYS = '''#!/bin/sh
cat <<'EOF'
Display #2 (activities from top to bottom):
    topResumedActivity=ActivityRecord{1 u0 com.example.agent/.Main t8}
Display #0 (activities from top to bottom):
      topResumedActivity=ActivityRecord{2 u0 com.example.chat/.Home t6}
EOF
'''


def run(directory, displays, agent, *args, fail=False):
    agent_file = Path(directory) / 'display.id'
    if agent is None:
        agent_file.unlink(missing_ok=True)
    else:
        agent_file.write_text(agent)
    env = dict(os.environ, PATH=f'{directory}/bin:{os.environ["PATH"]}', FAKE_DISPLAYS=displays,
               FAKE_CMD_FAIL='1' if fail else '0', SCREEN_OWNER_AGENT_DISPLAY_FILE=str(agent_file))
    result = subprocess.run(['/bin/sh', str(script), *args], capture_output=True, text=True, env=env, timeout=10)
    lines = result.stdout.splitlines()
    assert len(lines) == 1, result.stdout
    verdict = json.loads(lines[0])
    assert result.returncode == (3 if verdict['verdict'] == 'unknown' else 0)
    return verdict


with tempfile.TemporaryDirectory() as directory:
    bin_dir = Path(directory) / 'bin'
    bin_dir.mkdir()
    for name, body in [('cmd', FAKE_CMD), ('dumpsys', FAKE_DUMPSYS)]:
        (bin_dir / name).write_text(body)
        (bin_dir / name).chmod(0o755)

    def check(expected, displays, agent, *args, **kwargs):
        got = run(directory, displays, agent, *args, **kwargs)
        assert (got['verdict'], got['displayId']) == expected, (args, got)
        return got

    check(('act', 11), '0\n11', '11')                                    # active agent display, nothing requested
    check(('act', 11), '0\n11', '11', '--display', '11', '--package', 'com.example.app')
    check(('wait', 0), '0\n11', '11', '--display', '0')                  # display 0 is the person's
    got = check(('wait', 0), '0\n11', '11', '--package', 'com.example.chat', '--person-app', 'com.example.chat')
    assert 'already on display 0' in got['why']
    got = check(('wait', 0), '0\n11', '11', '--display', '11', '--package', 'com.example.chat')  # detected via dumpsys
    assert 'already on display 0' in got['why'] and 'com.example.chat' in got['why']
    check(('act', 11), '0\n11', '11', '--package', 'com.example.agent')  # agent app is not on display 0
    check(('wait', 0), '0', None)                                        # only display 0
    check(('wait', 0), '0', '11')                                        # registered display is not listed: inactive
    check(('wait', 0), '0\n11', '0')                                     # display 0 can never be the agent display
    check(('unknown', None), '0\n7\n11', '11', '--display', '7')         # listed but not the agent display
    check(('unknown', None), '0\n11', '11', '--display', '9')            # not listed
    check(('unknown', None), '0\n11', '11', '--display', '011')          # not a plain integer
    check(('unknown', None), '0\n11', '11', '--display', '1; rm x')
    check(('unknown', None), '0\n11', '11', '--package', 'a"b')
    check(('unknown', None), '11', '11')                                 # display 0 missing from listing
    check(('unknown', None), '', '11')
    check(('unknown', None), '0', '11', fail=True)                       # cmd display failed
    check(('unknown', None), '0', '11', '--bogus')
print('screen-owner verdict tests passed (host only, fake cmd/dumpsys).')
