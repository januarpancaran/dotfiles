#!/bin/bash

cmd_exists() {
  command -v "$1" > /dev/null 2>&1
}

SUDO_CMD=""

if cmd_exists sudo; then
  SUDO_CMD="sudo"
elif cmd_exists doas; then
  SUDO_CMD="doas"
else
  SUDO_CMD="sudo"
fi

set_config_dir() {
  CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
  mkdir -p "$CONF_DIR"
}

set_local_dir() {
  LOCAL_DIR="$HOME/.local"
  mkdir -p "$LOCAL_DIR"
}

backup_dir() {
  local dir="$1"
  if [ -e "$dir" ] || [ -L "$dir" ]; then
    mv -v "$dir" "${dir}.bak.$(date +%Y%m%d_%H%M%S)"
  fi
}

backup_file() {
  local file="$1"
  if [ -e "$file" ] || [ -L "$file" ]; then
    mv -v "$file" "${file}.bak.$(date +%Y%m%d_%H%M%S)"
  fi
}

get_aur_helper() {
  if cmd_exists paru; then
    printf '%s\n' paru
  elif cmd_exists yay; then
    printf '%s\n' yay
  else
    echo "No supported AUR helper found. Install paru or yay before running this installer." >&2
    return 1
  fi
}

install_cmd() {
  local aur_helper
  aur_helper="$(get_aur_helper)" || return 1
  "$aur_helper" -S --needed --noconfirm "$@"
}

delete_cmd() {
  local aur_helper
  aur_helper="$(get_aur_helper)" || return 1
  "$aur_helper" -Rns --noconfirm "$@"
}

link_file() {
  mkdir -p "$(dirname "$2")"
  ln -sf "$1" "$2"
}

add_group() {
  local username="${USER:-$(id -un)}"
  "$SUDO_CMD" usermod -aG "$1" "$username"
}

enable_service() {
  "$SUDO_CMD" systemctl enable "$@"
}

user_choice() {
  local label="$1"
  shift

  local choice=""
  read -rp "Install optional ${label}? [y/N] " choice || true

  case "$choice" in
  [Yy]*)
    echo "Installing ${label}..."
    "$@"
    ;;
  *)
    echo "Skipping ${label}"
    ;;
  esac
}

change_shell() {
  if [ "${SHELL:-}" = "$(command -v zsh)" ]; then
    echo "Shell is already zsh"
    return 0
  fi

  local shell_choice=""
  read -rp "Change shell to zsh? [y/N] " shell_choice || true

  case "$shell_choice" in
  [Yy]*)
    chsh -s "$(command -v zsh)"
    echo "Shell changed to zsh. Please logout and login again."
    ;;
  *)
    echo "Shell not changed"
    ;;
  esac
}
