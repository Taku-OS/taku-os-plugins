#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# One input -> one verdict line: may the agent act, and on which display?
# Usage: check.sh [--display N] [--package PKG] [--person-app PKG]
# Prints one JSON line {"verdict":"act|wait|unknown","displayId":N|null,"why":"..."}.
# Exit 0 for act/wait, 3 for unknown. Read-only: sends no input, launches nothing.
AGENT_FILE=${SCREEN_OWNER_AGENT_DISPLAY_FILE:-/data/local/agentos/virtual-display/display.id}

say() { printf '{"verdict":"%s","displayId":%s,"why":"%s"}\n' "$1" "$2" "$3"; }
wait_() { say wait 0 "$1"; exit 0; }
unknown() { say unknown null "$1"; exit 3; }

display= pkg= person=
while [ $# -gt 0 ]; do
  case "$1" in
    --display) [ $# -ge 2 ] || unknown "--display needs a number."; display=$2; shift 2;;
    --package) [ $# -ge 2 ] || unknown "--package needs a package name."; pkg=$2; shift 2;;
    --person-app) [ $# -ge 2 ] || unknown "--person-app needs a package name."; person=$2; shift 2;;
    *) unknown "Unknown argument: use --display, --package, --person-app.";;
  esac
done
case "$display" in *[!0-9]*|0?*) unknown "--display must be a plain non-negative integer.";; esac
for name in "$pkg" "$person"; do
  case "$name" in *[!A-Za-z0-9._]*) unknown "Package names may contain only letters, digits, dot and underscore.";; esac
done

raw=$(cmd display get-displays --ids-only 2>/dev/null) || unknown "Cannot read displays: cmd display get-displays failed."
ids=
for item in $raw; do
  case "$item" in *[!0-9]*|'') continue;; esac
  ids="$ids $item"
done
listed() { case "$ids " in *" $1 "*) return 0;; esac; return 1; }
listed 0 || unknown "cmd display did not list display 0, so the person's screen is unknown."

# The app on display 0 is only needed to apply the package rule. Best effort:
# if dumpsys is not available the rule is skipped, never guessed.
if [ -n "$pkg" ] && [ -z "$person" ]; then
  person=$(dumpsys activity activities 2>/dev/null \
    | sed -n '/^ *Display #0 /,/^ *Display #/p' \
    | grep -m1 'topResumedActivity=ActivityRecord' \
    | sed -n 's/.*ActivityRecord{[^ ]* u[0-9]* \([A-Za-z0-9._]*\)\/.*/\1/p')
fi
shown=
[ -n "$person" ] && shown=" (showing $person)"

if [ "$display" = 0 ]; then
  wait_ "Display 0 is the person's screen$shown. Agent input there would take their focus."
fi
if [ -n "$display" ] && ! listed "$display"; then
  unknown "Display $display does not exist. Listed displays:$ids."
fi
if [ -n "$pkg" ] && [ "$person" = "$pkg" ]; then
  wait_ "$pkg is already on display 0. Moving it would take the screen from the person."
fi

agent=$(cat "$AGENT_FILE" 2>/dev/null)
case "$agent" in *[!0-9]*) agent=;; esac
available=
if [ -n "$agent" ] && [ "$agent" -gt 0 ] 2>/dev/null && listed "$agent"; then available=1; fi
if [ -n "$display" ] && { [ -z "$available" ] || [ "$display" != "$agent" ]; }; then
  unknown "Display $display is not the active agent display."
fi
if [ -n "$available" ]; then
  say act "$agent" "Agent display $agent is active; display 0 stays with the person$shown."
  exit 0
fi
wait_ "No active agent display is available$shown. Create an agent display first."
