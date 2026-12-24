#!/bin/bash

FEDORA_PACKAGES=(
  7zip
  ImageMagick
  NetworkManager
  adw-gtk3-theme
  alsa-firmware
  alsa-utils
  aspnetcore-runtime-11.0
  aspnetcore-targeting-pack-11.0
  bat
  bibata-cursor-theme
  bluez
  brave-origin
  cargo
  chafa
  curl
  discord
  dotnet-runtime-11.0
  dotnet-sdk-11.0
  falcond
  fastfetch
  fd-find
  ffmpeg
  ffmpegthumbnailer
  fontconfig
  fzf
  gamescope
  gdm
  gh
  ghostty
  git
  gnome-control-center
  gnome-keyring
  gnome-keyring-pam
  golang
  google-noto-color-emoji-fonts
  google-noto-sans-cjk-fonts
  google-noto-sans-fonts
  google-noto-serif-cjk-fonts
  google-noto-serif-fonts
  grim
  gvfs-afc
  gvfs-goa
  gvfs-gphoto2
  gvfs-mtp
  gvfs-nfs
  gvfs-smb
  htop
  java-latest-openjdk-devel
  jetbrainsmono-nerd-fonts
  less
  libnotify
  loupe
  luciole
  mangohud
  mpv
  nautilus
  neovim
  niri
  noctalia
  nwg-look
  obs-studio
  papers
  pipewire
  pipewire-alsa
  pipewire-pulseaudio
  podman
  podman-compose
  podman-docker
  protonplus
  qt6ct
  ripgrep
  ruby
  rust
  slurp
  socat
  spotify-launcher
  starship
  steam
  telegram-desktop
  terra-protontricks
  trash-cli
  tree
  tuned
  tuned-ppd
  umbriel
  unrar
  unzip
  wireplumber
  wl-clipboard
  wl-mirror
  wlsunset
  xdg-desktop-portal-gnome
  xdg-desktop-portal-gtk
  xdg-desktop-portal-umbriel
  xwayland-satellite
  yazi
  zed
  zig
  zip
  zotero
  zoxide
  zram-generator
  zsh
)

setup_brave_repo() {
  if [ -f /etc/yum.repos.d/brave-browser.repo ]; then
    echo "Brave repository already configured."
    return 0
  fi

  echo "Adding Brave repository..."
  "$SUDO_CMD" dnf install -y dnf-plugins-core
  "$SUDO_CMD" dnf config-manager addrepo --overwrite --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
}

install_colloid_icon_theme() {
  echo "Installing Colloid icon theme (Pink, Catppuccin)..."
  local tmp_dir
  tmp_dir="$(mktemp -d)"

  local status=0
  if git clone --depth 1 https://github.com/vinceliuice/Colloid-icon-theme.git "$tmp_dir/Colloid-icon-theme"; then
    (
      cd "$tmp_dir/Colloid-icon-theme" || exit 1
      "$SUDO_CMD" ./install.sh -d /usr/share/icons -s catppuccin -t pink
    ) || status=$?
  else
    status=$?
  fi

  rm -rf "$tmp_dir"
  return "$status"
}

install_fedora_packages() {
  setup_brave_repo

  echo "Installing Fedora packages using dnf..."
  "$SUDO_CMD" dnf upgrade -y
  "$SUDO_CMD" dnf install -y "${FEDORA_PACKAGES[@]}"

  install_colloid_icon_theme
}
