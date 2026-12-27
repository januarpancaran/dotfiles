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
  bun-bin
  cargo
  chafa
  cmake
  composer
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
  gcc-c++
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
  kf6-kcolorscheme-devel
  kf6-kconfig-devel
  kf6-kiconthemes-devel
  kf6-qqc2-desktop-style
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
  nss-tools
  nwg-look
  obs-studio
  onlyoffice-desktopeditors
  papers
  patch
  php
  pipewire
  pipewire-alsa
  pipewire-pulseaudio
  podman
  podman-compose
  podman-docker
  protonplus
  qt6-qtbase-devel
  qt6-qtbase-private-devel
  qt6-qtdeclarative-devel
  qt6-qttools-devel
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
  xorg-x11-font-utils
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

setup_onlyoffice_repo() {
  if [ -f /etc/yum.repos.d/onlyoffice.repo ]; then
    echo "ONLYOFFICE repository already configured."
    return 0
  fi

  echo "Adding ONLYOFFICE repository..."
  "$SUDO_CMD" dnf install -y https://download.onlyoffice.com/repo/centos/main/noarch/onlyoffice-repo.noarch.rpm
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

install_qt6ct_kde() {
  echo "Building and installing qt6ct-kde (patched qt6ct)..."
  local tmp_dir
  tmp_dir="$(mktemp -d)"

  # Matches the pinned version targeted by the AUR qt6ct-kde patch.
  local qt6ct_version="0.11"
  local patch_url="https://aur.archlinux.org/cgit/aur.git/plain/qt6ct-shenanigans.patch?h=qt6ct-kde"
  local status=0

  if git clone --depth 1 --branch "$qt6ct_version" https://www.opencode.net/trialuser/qt6ct.git "$tmp_dir/qt6ct" &&
    curl -fsSL "$patch_url" -o "$tmp_dir/qt6ct-shenanigans.patch"; then
    (
      set -e
      patch -d "$tmp_dir/qt6ct" -p1 < "$tmp_dir/qt6ct-shenanigans.patch"
      cmake -B "$tmp_dir/build" -S "$tmp_dir/qt6ct" -DCMAKE_INSTALL_PREFIX=/usr
      cmake --build "$tmp_dir/build" --parallel "$(nproc)"
      "$SUDO_CMD" cmake --install "$tmp_dir/build"
      "$SUDO_CMD" ldconfig
    ) || status=$?
  else
    status=$?
  fi

  rm -rf "$tmp_dir"
  return "$status"
}

install_fedora_packages() {
  setup_brave_repo
  setup_onlyoffice_repo

  echo "Installing Fedora packages using dnf..."
  "$SUDO_CMD" dnf upgrade -y
  "$SUDO_CMD" dnf install -y "${FEDORA_PACKAGES[@]}"

  install_colloid_icon_theme
  install_qt6ct_kde
}
