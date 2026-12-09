#!/usr/bin/env bash
# Allow SSH login with keys only, and never as root.
# Copies macos/ssh/sshd_config.d/000-key-only.conf to /etc/ssh/sshd_config.d/.
# Uses sudo. Not part of bootstrap.sh: run it by hand after
# ~/.ssh/authorized_keys has a key, so the Mac does not lock you out.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${script_dir}/.." && pwd)"
src="${repo_root}/ssh/sshd_config.d/000-key-only.conf"
dest="/etc/ssh/sshd_config.d/000-key-only.conf"

log() {
  printf '[sshd] %s\n' "$*"
}

if cmp -s "$src" "$dest"; then
  log "${dest} already up to date"
  exit 0
fi

if ! grep -qE '^(ssh-|ecdsa-|sk-)' "${HOME}/.ssh/authorized_keys" 2>/dev/null; then
  log "~/.ssh/authorized_keys has no key. Add one first, or SSH login stops working."
  exit 1
fi

if [ -e "$dest" ]; then
  backup="${dest}.bak.$(date +%Y%m%d-%H%M%S)"
  sudo cp "$dest" "$backup"
  log "Backed up ${dest} to ${backup}"
fi
sudo install -m 644 -o root -g wheel "$src" "$dest"
log "Installed ${dest}"

# sshd -t needs host keys, which macOS makes when Remote Login is first turned on.
if ls /etc/ssh/ssh_host_*_key >/dev/null 2>&1; then
  if ! sudo sshd -t; then
    sudo rm -f "$dest"
    log "sshd -t failed. Removed ${dest}."
    exit 1
  fi
  log "sshd -t passed. New SSH connections use the new settings."
else
  log "No host keys yet. Turn on Remote Login, then run: sudo sshd -t"
fi
