#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# One input -> one JSON line for controlling app.zer0.z0live on Android / Taku OS.
set -eu

PKG="app.zer0.z0live"
ACTION=""
ORB="jarvis-orb"
THEME="jarvis"
SIZE="168"
FOLLOW="false"
TARGET_PKG="$PKG"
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
    --orb) ORB="${2:-}"; shift 2 ;;
    --theme) THEME="${2:-}"; shift 2 ;;
    --size) SIZE="${2:-}"; shift 2 ;;
    --follow-app-theme) FOLLOW="${2:-false}"; shift 2 ;;
    --package) TARGET_PKG="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN="1"; shift 1 ;;
    *) fail_json "unknown argument: $1" ;;
  esac
done

[ -n "$ACTION" ] || fail_json "missing required --action (status|start|mute|end|set-orb|open-picker|set-default)"

validate_orb() {
  case "$1" in
    jarvis-orb|ice-orb|thinking-orbs) return 0 ;;
    *) fail_json "unsupported orb '$1' (allowed: jarvis-orb, ice-orb, thinking-orbs)" ;;
  esac
}

validate_theme() {
  case "$1" in
    jarvis|talk|canvas|dash|glass|terminal|paper|synth) return 0 ;;
    *) fail_json "unsupported theme '$1'" ;;
  esac
}

validate_size() {
  case "$1" in
    ''|*[!0-9]*) fail_json "size must be an integer in 96..260" ;;
  esac
  if [ "$1" -lt 96 ] || [ "$1" -gt 260 ]; then
    fail_json "size '$1' out of range (96..260)"
  fi
}

validate_pkg() {
  case "$1" in
    ''|*[!A-Za-z0-9._]*) fail_json "invalid Android package name '$1'" ;;
  esac
}

run_android() {
  if [ "$DRY_RUN" = "1" ]; then
    return 0
  fi
  "$@" >/dev/null 2>&1
}

case "$ACTION" in
  status)
    if [ -n "${TAKU_MOCK_STATUS:-}" ]; then
      printf '%s\n' "$TAKU_MOCK_STATUS"
      exit 0
    fi
    if ! command -v pm >/dev/null 2>&1 || ! command -v cmd >/dev/null 2>&1; then
      printf '{"ok":true,"action":"status","available":false,"installed":false,"defaultAssistant":null,"why":"android shell tools unavailable on this host"}\n'
      exit 0
    fi
    INSTALLED="false"
    if pm list packages "$PKG" 2>/dev/null | grep -Fq "package:$PKG"; then
      INSTALLED="true"
    fi
    HOLDER="$(cmd role get-role-holders --user 0 android.app.role.ASSISTANT 2>/dev/null | tr -d '\r\n' || true)"
    IS_DEFAULT="false"
    [ "$HOLDER" = "$PKG" ] && IS_DEFAULT="true"
    printf '{"ok":true,"action":"status","available":true,"installed":%s,"isDefaultAssistant":%s,"defaultAssistant":"%s"}\n' \
      "$INSTALLED" "$IS_DEFAULT" "$(json_escape "$HOLDER")"
    ;;

  start|mute|end)
    INTENT_ACTION="z0live.action.$(printf '%s' "$ACTION" | tr '[:lower:]' '[:upper:]')"
    if [ "$DRY_RUN" != "1" ]; then
      command -v am >/dev/null 2>&1 || fail_json "am command unavailable"
      run_android am start -a "$INTENT_ACTION" -p "$PKG" || fail_json "failed sending $INTENT_ACTION to $PKG"
    fi
    printf '{"ok":true,"action":"%s","intent":"%s","package":"%s","dryRun":%s}\n' \
      "$ACTION" "$INTENT_ACTION" "$PKG" "$( [ "$DRY_RUN" = "1" ] && echo true || echo false )"
    ;;

  set-orb)
    validate_orb "$ORB"
    validate_theme "$THEME"
    validate_size "$SIZE"
    case "$FOLLOW" in true|false) ;; *) fail_json "follow-app-theme must be true or false" ;; esac
    if [ "$DRY_RUN" != "1" ]; then
      command -v am >/dev/null 2>&1 || fail_json "am command unavailable"
      run_android am broadcast -a z0live.action.SET_ORB_CONFIG -p "$PKG" \
        --es orb "$ORB" --es theme "$THEME" --ei size_dp "$SIZE" --ez follow_app_theme "$FOLLOW" \
        || fail_json "failed broadcasting z0live.action.SET_ORB_CONFIG"
    fi
    printf '{"ok":true,"action":"set-orb","package":"%s","orb":"%s","theme":"%s","sizeDp":%s,"followAppTheme":%s,"dryRun":%s}\n' \
      "$PKG" "$ORB" "$THEME" "$SIZE" "$FOLLOW" "$( [ "$DRY_RUN" = "1" ] && echo true || echo false )"
    ;;

  open-picker)
    if [ "$DRY_RUN" != "1" ]; then
      command -v am >/dev/null 2>&1 || fail_json "am command unavailable"
      run_android am start -a android.settings.VOICE_INPUT_SETTINGS || fail_json "failed opening digital assistant picker"
    fi
    printf '{"ok":true,"action":"open-picker","intent":"android.settings.VOICE_INPUT_SETTINGS","dryRun":%s}\n' \
      "$( [ "$DRY_RUN" = "1" ] && echo true || echo false )"
    ;;

  set-default)
    validate_pkg "$TARGET_PKG"
    if [ "$DRY_RUN" != "1" ]; then
      command -v cmd >/dev/null 2>&1 || fail_json "cmd command unavailable"
      run_android cmd role add-role-holder --user 0 android.app.role.ASSISTANT "$TARGET_PKG" \
        || fail_json "failed setting ROLE_ASSISTANT to $TARGET_PKG"
    fi
    printf '{"ok":true,"action":"set-default","role":"android.app.role.ASSISTANT","package":"%s","dryRun":%s}\n' \
      "$TARGET_PKG" "$( [ "$DRY_RUN" = "1" ] && echo true || echo false )"
    ;;

  *)
    fail_json "unknown action '$ACTION'"
    ;;
esac
