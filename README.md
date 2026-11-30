# Dotfiles Installer

Installer and desktop configuration scripts for Arch Linux.

## Prerequisites

Prepare the system before running the installer. These steps are intentionally **not** performed by the installer:

- Arch Linux with the `multilib` repository enabled
- CachyOS repositories installed and configured
- An AUR helper installed: `paru` or `yay`
- `sudo` access and an internet connection

The installer uses the available AUR helper to install the package array defined directly in `scripts/setup-packages.sh`. The array includes packages from the configured repositories and the AUR. The helper performs a full system upgrade as part of installation.

## Install

```bash
cd ~/Documents/github/dotfiles
./install.sh
```

The installer installs packages including Bluetooth, the PipeWire/ALSA audio stack, Tela Circle Nord icons, and JetBrains Mono Nerd Font. It applies the remaining theme/configuration scripts, enables system services (including Bluetooth) and PipeWire user services, adds the user to the `docker` group, copies dotfiles with backups, and offers optional Cloudflare DNS and ZRAM setup. It can also offer to change the login shell to zsh. Services are enabled without being started; reboot after installation.

## Package list

Edit the `ARCH_PACKAGES` array in `scripts/setup-packages.sh` to change the package selection. PostgreSQL and MariaDB are not installed or enabled.

The installer does not configure multilib or CachyOS repositories and does not install an AUR helper. Make sure all prerequisites are ready first.

## Optional setup

### Cloudflare DNS

The optional DNS step writes `/etc/systemd/resolved.conf.d/cloudflare.conf` with the configured Cloudflare DNS-over-TLS servers, then runs the following NetworkManager setup:

```bash
sudo mkdir -p /etc/NetworkManager/conf.d
printf '[main]\ndns=systemd-resolved\nrc-manager=symlink\n' | sudo tee /etc/NetworkManager/conf.d/10-dns.conf
sudo ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
sudo systemctl restart NetworkManager
```

The installer applies the equivalent commands through its `sudo`/`doas` helper. `systemd-resolved` is enabled by the service setup. Check the active resolver with:

```bash
resolvectl status
```

### ZRAM

The optional ZRAM setup writes `/etc/systemd/zram-generator.conf` for a zstd-compressed device sized to half of physical RAM, then enables the generated ZRAM service. Verify it with:

```bash
swapon --show
```

## Configuration and backups

The installer copies configuration files into `~/.config/` and selected dotfiles into `~/`. Existing files or directories are backed up with a `.bak.YYYYMMDD_HHMMSS` suffix before being replaced.

## Script layout

- `install.sh` — main installer
- `scripts/setup-packages.sh` — package array and installation using `paru` or `yay`
- `scripts/setup-services.sh` — enables system and user services
- `scripts/setup-groups.sh` — configures user groups
- `scripts/setup-dns.sh` — optional Cloudflare DNS configuration
- `scripts/setup-zram.sh` — optional ZRAM configuration
- `scripts/setup-configs.sh` — copies dotfiles
- `scripts/setup-dracula-gtk4.sh` — Dracula GTK configuration

## After installation

Log out and back in for group changes to take effect. If you switched to zsh, start a new login session. Verify optional DNS or ZRAM setup using the commands above.
