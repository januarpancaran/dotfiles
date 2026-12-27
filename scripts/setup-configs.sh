#!/bin/bash

copy_configs() {
  echo "Copying configuration files..."

  set_config_dir

  # Config directories to copy to ~/.config
  local -a conf_dirs=(
    MangoHud
    dxvk
    environment.d
    fastfetch
    ghostty
    luciole
    mpv
    niri
    noctalia
    starship
    umbriel
    xdg-desktop-portal
  )

  # Config files to copy to ~/.config
  local -a conf_files=(
    mimeapps.list
  )

  # Home files to copy to ~/
  local -a home_files=(
    .bashrc
    .ideavimrc
    .vimrc
    .zshrc
  )

  echo "Copying config directories to $CONF_DIR..."
  for dir in "${conf_dirs[@]}"; do
    local src="$ROOT_DIR/$dir"

    if [ ! -d "$src" ]; then
      echo "Skipping $dir (not found)"
      continue
    fi

    local dest="${CONF_DIR}/$dir"

    if [ -e "$dest" ]; then
      backup_dir "$dest"
    fi

    cp -r "$src" "$dest"
    echo "✓ Copied $dir -> $dest"
  done

  echo ""
  echo "Copying config files to $CONF_DIR..."
  for file in "${conf_files[@]}"; do
    local src="$ROOT_DIR/$file"

    if [ ! -f "$src" ]; then
      echo "Skipping $file (not found)"
      continue
    fi

    local dest="${CONF_DIR}/$file"

    if [ -f "$dest" ]; then
      backup_file "$dest"
    fi

    cp "$src" "$dest"
    echo "✓ Copied $file -> $dest"
  done

  echo ""
  echo "Copying dotfiles to home directory..."
  for file in "${home_files[@]}"; do
    local src="$ROOT_DIR/$file"

    if [ ! -f "$src" ]; then
      echo "Skipping $file (not found)"
      continue
    fi

    local dest="$HOME/$file"

    if [ -f "$dest" ]; then
      backup_file "$dest"
    fi

    cp "$src" "$dest"
    echo "✓ Copied $file -> $dest"
  done

  echo ""
  echo "Linking qt6ct configuration for root..."
  "$SUDO_CMD" mkdir -p /root/.config/qt6ct
  "$SUDO_CMD" ln -sfn "$CONF_DIR/qt6ct/qt6ct.conf" /root/.config/qt6ct/qt6ct.conf
  echo "✓ Linked $CONF_DIR/qt6ct/qt6ct.conf -> /root/.config/qt6ct/qt6ct.conf"

  echo ""
  echo "Configuration files copied successfully!"
  echo "Backups are saved with timestamp extensions (.bak.YYYYMMDD_HHMMSS)"
}
