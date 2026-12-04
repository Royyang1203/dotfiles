#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() {
  printf '\n[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

require_cmd() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required command: $cmd" >&2
    exit 1
  fi
}

log "Checking prerequisites"
require_cmd git
require_cmd curl

log "Installing Homebrew packages"
"${script_dir}/install-brew-packages.sh"

log "Setting up zsh"
"${script_dir}/setup-zsh.sh"

log "Setting up iTerm2"
"${script_dir}/setup-iterm2.sh"

log "Installing AI tools (Claude Code, Codex)"
"${script_dir}/install-ai-tools.sh"

log "Linking app configs"
"${script_dir}/setup-configs.sh"

log "Setting macOS preferences"
"${script_dir}/setup-macos-defaults.sh"

log "Bootstrap complete"
