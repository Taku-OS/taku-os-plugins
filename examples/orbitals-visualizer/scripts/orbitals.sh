#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Deterministic @kvnloo/orbitals catalog, Blackboard frame builder, and floating-orb config bridge.
set -eu

ACTION=""
TOPOLOGY="unknown"
EPOCH="1"
LANES=""
ORB="jarvis-orb"
THEME="jarvis"
SIZE="168"
TARGET_PKG="app.zer0.z0live"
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
    --topology) TOPOLOGY="${2:-unknown}"; shift 2 ;;
    --epoch) EPOCH="${2:-1}"; shift 2 ;;
    --lanes) LANES="${2:-}"; shift 2 ;;
    --orb) ORB="${2:-}"; shift 2 ;;
    --theme) THEME="${2:-}"; shift 2 ;;
    --size) SIZE="${2:-}"; shift 2 ;;
    --package) TARGET_PKG="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN="1"; shift 1 ;;
    *) fail_json "unknown argument: $1" ;;
  esac
done

[ -n "$ACTION" ] || fail_json "missing required --action (catalog|blackboard|push-orb)"

normalize_topology() {
  case "$1" in
    solo|paired|pipeline|ring|parallel|star|hierarchy|council|supervisor|blackboard|marketplace|cluster|mesh|swarm|hybrid|craid)
      printf '%s' "$1"
      ;;
    *)
      printf 'unknown'
      ;;
  esac
}

validate_orb() {
  case "$1" in
    jarvis-orb|ice-orb|thinking-orbs) return 0 ;;
    *) fail_json "unsupported orb '$1'" ;;
  esac
}

validate_theme() {
  case "$1" in
    jarvis|talk|canvas|dash|glass|terminal|paper|synth) return 0 ;;
    *) fail_json "unsupported theme '$1'" ;;
  esac
}

validate_size() {
  case "$1" in ''|*[!0-9]*) fail_json "size must be an integer in 96..260" ;; esac
  if [ "$1" -lt 96 ] || [ "$1" -gt 260 ]; then
    fail_json "size '$1' out of range (96..260)"
  fi
}

case "$ACTION" in
  catalog)
    printf '{"ok":true,"action":"catalog","orbs":["jarvis-orb","ice-orb","thinking-orbs"],"themes":["jarvis","talk","canvas","dash","glass","terminal","paper","synth"],"elements":["solo","paired","pipeline","ring","parallel","star","hierarchy","council","supervisor","blackboard","marketplace","cluster","mesh","swarm","hybrid","craid","unknown"]}\n'
    ;;

  blackboard)
    case "$EPOCH" in ''|*[!0-9]*) fail_json "epoch must be a non-negative integer" ;; esac
    NORM_TOP="$(normalize_topology "$TOPOLOGY")"
    LANES_JSON=""
    if [ -n "$LANES" ]; then
      OLD_IFS="$IFS"
      IFS=','
      for pair in $LANES; do
        IFS="$OLD_IFS"
        id="${pair%%:*}"
        st="${pair#*:}"
        [ "$id" != "$pair" ] || fail_json "lane entry '$pair' must be id:state"
        case "$st" in
          thinking|answered|failed|timeout|retrying|blocked|retired) ;;
          *) fail_json "unsupported lane state '$st'" ;;
        esac
        case "$id" in ''|*[!A-Za-z0-9._-]*) fail_json "invalid lane id '$id'" ;; esac
        if [ -n "$LANES_JSON" ]; then
          LANES_JSON="$LANES_JSON,\"$id\":\"$st\""
        else
          LANES_JSON="\"$id\":\"$st\""
        fi
        IFS=','
      done
      IFS="$OLD_IFS"
    fi
    printf '{"ok":true,"action":"blackboard","element":"%s","blackboard":{"epoch":%s,"entries":[],"lanes":{%s}}}\n' \
      "$NORM_TOP" "$EPOCH" "$LANES_JSON"
    ;;

  push-orb)
    validate_orb "$ORB"
    validate_theme "$THEME"
    validate_size "$SIZE"
    case "$TARGET_PKG" in ''|*[!A-Za-z0-9._]*) fail_json "invalid package '$TARGET_PKG'" ;; esac
    if [ "$DRY_RUN" != "1" ]; then
      command -v am >/dev/null 2>&1 || fail_json "am command unavailable"
      am broadcast -a z0live.action.SET_ORB_CONFIG -p "$TARGET_PKG" \
        --es orb "$ORB" --es theme "$THEME" --ei size_dp "$SIZE" >/dev/null 2>&1 \
        || fail_json "failed broadcasting z0live.action.SET_ORB_CONFIG"
    fi
    printf '{"ok":true,"action":"push-orb","package":"%s","config":{"orb":"%s","theme":"%s","sizeDp":%s},"dryRun":%s}\n' \
      "$TARGET_PKG" "$ORB" "$THEME" "$SIZE" "$( [ "$DRY_RUN" = "1" ] && echo true || echo false )"
    ;;

  *)
    fail_json "unknown action '$ACTION'"
    ;;
esac
