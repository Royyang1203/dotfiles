#!/usr/bin/env bash
# macOS preferences set with `defaults`. Writes only the values that differ,
# then restarts the app that reads them.
set -euo pipefail

log() {
  printf '[macos-defaults] %s\n' "$*"
}

dock_changed=0

# set_dock <key> <type> <value> <value as `defaults read` prints it>
set_dock() {
  local key="$1" type="$2" value="$3" expected="$4"
  if [ "$(defaults read com.apple.dock "$key" 2>/dev/null)" = "$expected" ]; then
    return
  fi
  defaults write com.apple.dock "$key" "-${type}" "$value"
  log "Dock: ${key} = ${value}"
  dock_changed=1
}

# Dock: hide automatically. Show and hide at once, with no delay and no slide animation.
set_dock autohide bool true 1
set_dock autohide-delay float 0 0
set_dock autohide-time-modifier float 0 0

if [ "$dock_changed" = 1 ]; then
  killall Dock >/dev/null 2>&1 || true
  log "Restarted Dock"
else
  log "Dock settings already set"
fi
