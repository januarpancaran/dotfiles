#!/bin/bash

setup_tlp() {
  local root_dir="${ROOT_DIR:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)}"
  local src="$root_dir/tlp/tlp.conf"
  local dest="/etc/tlp.conf"

  echo "Configuring TLP..."

  if [ ! -f "$src" ]; then
    echo "Error: TLP config not found at $src" >&2
    return 1
  fi

  if [ -e "$dest" ] || [ -L "$dest" ]; then
    "$SUDO_CMD" mv -v "$dest" "${dest}.bak.$(date +%Y%m%d_%H%M%S)"
  fi

  "$SUDO_CMD" cp "$src" "$dest"
  echo "✓ Copied TLP config -> $dest"

  echo "Masking systemd-rfkill units to avoid conflicts with TLP..."
  if ! "$SUDO_CMD" systemctl mask systemd-rfkill.service systemd-rfkill.socket; then
    echo "Warning: Failed to mask systemd-rfkill units"
  fi
}
