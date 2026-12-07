#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Safe Taku OS bridge for kvnloo/elements (Display-0 guarded launches + z0live orb config sync).
set -eu

ACTION=""
PKG="com.t3tools.t3code.z0live"
DISPLAY_ID=""
ALLOW_MAIN="0"
ROUTE=""
ORB="jarvis-orb"
THEME="jarvis"
SIZE="168"
FOLLOW="false"
DRY_RUN="0"

json_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

fail_json() {
  printf '{"ok":false,"action":"%s","error":"%s"}\n' "$(json_escape "$ACTION")" "$(json_escape "$1")"
  exit 1
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --action) ACTION="${2:-}"; shift 2 ;;
    --package) PKG="${2:-}"; shift 2 ;;
    --display) DISPLAY_ID="${2:-}"; shift 2 ;;
    --allow-main-display) ALLOW_MAIN="1"; shift 1 ;;
    --route) ROUTE="${2:-}"; shift 2 ;;
    --orb) ORB="${2:-}"; shift 2 ;;
    --theme) THEME="${2:-}"; shift 2 ;;
    --size) SIZE="${2:-}"; shift 2 ;;
    --follow-app-theme) FOLLOW="${2:-false}"; shift 2 ;;
    --dry-run) DRY_RUN="1"; shift 1 ;;
    *) fail_json "unknown argument: $1" ;;
  esac
done

[ -n "$ACTION" ] || fail_json "missing required --action (detect|open|sync-orb)"

case "$PKG" in
  com.t3tools.t3code.z0live|com.t3tools.t3code|com.t3tools.t3code.preview) ;;
  *) fail_json "unsupported Elements package '$PKG'" ;;
esac

case "$ACTION" in
  detect)
    if [ -n "${TAKU_MOCK_PACKAGES:-}" ]; then
      FOUND=""
      for candidate in com.t3tools.t3code.z0live com.t3tools.t3code com.t3tools.t3code.preview; do
        if printf '%s\n' "$TAKU_MOCK_PACKAGES" | grep -Fq "package:$candidate"; then
          FOUND="$candidate"
          break
        fi
      done
      if [ -n "$FOUND" ]; then
        printf '{"ok":true,"action":"detect","installed":true,"package":"%s"}\n' "$FOUND"
      else
        printf '{"ok":true,"action":"detect","installed":false,"package":null}\n'
      fi
      exit 0
    fi
    if ! command -v pm >/dev/null 2>&1; then
      printf '{"ok":true,"action":"detect","installed":false,"package":null,"why":"pm unavailable on this host"}\n'
      exit 0
    fi
    FOUND=""
    for candidate in com.t3tools.t3code.z0live com.t3tools.t3code com.t3tools.t3code.preview; do
      if pm list packages "$candidate" 2>/dev/null | grep -Fq "package:$candidate"; then
        FOUND="$candidate"
        break
      fi
    done
    if [ -n "$FOUND" ]; then
      printf '{"ok":true,"action":"detect","installed":true,"package":"%s"}\n' "$FOUND"
    else
      printf '{"ok":true,"action":"detect","installed":false,"package":null}\n'
    fi
    ;;

  open)
    [ -n "$DISPLAY_ID" ] || fail_json "missing required --display <id> (refuses implicit Display 0)"
    case "$DISPLAY_ID" in ''|*[!0-9]*) fail_json "display must be a non-negative integer" ;; esac
    if [ "$DISPLAY_ID" -eq 0 ] && [ "$ALLOW_MAIN" != "1" ]; then
      fail_json "refusing Display 0 without --allow-main-display to protect user focus"
    fi
    URI=""
    if [ -n "$ROUTE" ]; then
      case "$ROUTE" in
        *..*|*[!A-Za-z0-9/_-]*) fail_json "invalid route '$ROUTE'" ;;
      esac
      URI="t3code://$ROUTE"
    fi
    if [ "$DRY_RUN" != "1" ]; then
      command -v am >/dev/null 2>&1 || fail_json "am command unavailable"
      if [ -n "$URI" ]; then
        am start --display "$DISPLAY_ID" -a android.intent.action.VIEW -d "$URI" -p "$PKG" >/dev/null 2>&1 \
          || fail_json "failed opening $URI on display $DISPLAY_ID"
      else
        am start --display "$DISPLAY_ID" -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p "$PKG" >/dev/null 2>&1 \
          || fail_json "failed launching $PKG on display $DISPLAY_ID"
      fi
    fi
    printf '{"ok":true,"action":"open","package":"%s","displayId":%s,"uri":"%s","dryRun":%s}\n' \
      "$PKG" "$DISPLAY_ID" "$(json_escape "$URI")" "$( [ "$DRY_RUN" = "1" ] && echo true || echo false )"
    ;;

  sync-orb)
    case "$ORB" in jarvis-orb|ice-orb|thinking-orbs) ;; *) fail_json "unsupported orb '$ORB'" ;; esac
    case "$THEME" in jarvis|talk|canvas|dash|glass|terminal|paper|synth) ;; *) fail_json "unsupported theme '$THEME'" ;; esac
    case "$SIZE" in ''|*[!0-9]*) fail_json "size must be an integer in 96..260" ;; esac
    if [ "$SIZE" -lt 96 ] || [ "$SIZE" -gt 260 ]; then fail_json "size '$SIZE' out of range (96..260)"; fi
    case "$FOLLOW" in true|false) ;; *) fail_json "follow-app-theme must be true or false" ;; esac
    if [ "$DRY_RUN" != "1" ]; then
      command -v am >/dev/null 2>&1 || fail_json "am command unavailable"
      am broadcast -a z0live.action.SET_ORB_CONFIG -p app.zer0.z0live \
        --es orb "$ORB" --es theme "$THEME" --ei size_dp "$SIZE" --ez follow_app_theme "$FOLLOW" >/dev/null 2>&1 \
        || fail_json "failed syncing orb config to app.zer0.z0live"
    fi
    printf '{"ok":true,"action":"sync-orb","source":"%s","target":"app.zer0.z0live","orb":"%s","theme":"%s","sizeDp":%s,"followAppTheme":%s,"dryRun":%s}\n' \
      "$PKG" "$ORB" "$THEME" "$SIZE" "$FOLLOW" "$( [ "$DRY_RUN" = "1" ] && echo true || echo false )"
    ;;

  *)
    fail_json "unknown action '$ACTION'"
    ;;
esac
