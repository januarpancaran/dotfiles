# My Dotfiles

Installer and desktop configuration scripts for Fedora Linux.

## Prerequisites

Prepare the system before running the installer. These steps are intentionally **not** performed by the installer:

- Fedora Linux with **both** RPM Fusion (Free and Nonfree) and Terra (`terra` and `terra-extras`) enabled before installing
- `sudo` access and an internet connection

The installer uses `dnf` to upgrade the system and install the package array defined in `scripts/setup-packages.sh`. It also adds the Brave repository for `brave-origin` and the ONLYOFFICE repository for `onlyoffice-desktopeditors`, installs Colloid Pink Catppuccin icons into `/usr/share/icons` from a temporary clone, and builds/installs `qt6ct-kde` (upstream `qt6ct` patched with the AUR `qt6ct-shenanigans.patch`) into `/usr`.

## Install

```bash
git clone https://github.com/januarpancaran/dotfiles.git
cd dotfiles
./install.sh
```

The installer installs packages including Bluetooth, the PipeWire/ALSA audio stack, Podman (`podman-compose` and `podman-docker`), `tuned`/`tuned-ppd`, `falcond`, Colloid Pink Catppuccin icons, `qt6ct-kde`, and JetBrains Mono Nerd Font. It enables system services (including Bluetooth, `falcond`, `tuned`, and `tuned-ppd`), force-enables `gdm` as the display manager, enables user services (PipeWire and `podman.socket`), adds the user to the `falcond` group, copies dotfiles with backups, and offers optional Cloudflare DNS and ZRAM setup. It can also offer to change the login shell to zsh. Services are enabled without being started; reboot after installation.

## Package list

Edit the `FEDORA_PACKAGES` array in `scripts/setup-packages.sh` to change the package selection.

The installer does not configure RPM Fusion or Terra repositories. Make sure all prerequisites are ready first (the Brave repository for `brave-origin` and the ONLYOFFICE repository for `onlyoffice-desktopeditors` are added automatically).

## Optional setup

### Cloudflare DNS

The optional DNS step writes `/etc/systemd/resolved.conf.d/cloudflare.conf` with the configured Cloudflare DNS-over-TLS servers and restarts `systemd-resolved`. Fedora already uses the `systemd-resolved` stub resolver by default, so no NetworkManager override or `/etc/resolv.conf` symlink change is needed. Check the active resolver with:

```bash
resolvectl status
```

### ZRAM

The optional ZRAM setup writes `/etc/systemd/zram-generator.conf` for a `zstd(level=1)`-compressed device sized to `min(ram, 8192)` with swap priority `100`, writes `/etc/sysctl.d/99-zram.conf` (`vm.swappiness = 180`, `vm.page-cluster = 0`, `vm.watermark_boost_factor = 0`, `vm.watermark_scale_factor = 125`), applies sysctl settings, reloads systemd, enables the ZRAM service via `enable_zram_service`, and restarts `systemd-zram-setup@zram0.service`. Verify it with:

```bash
swapon --show
```

## Configuration and backups

The installer copies configuration files into `~/.config/` and selected dotfiles into `~/`. Existing files or directories are backed up with a `.bak.YYYYMMDD_HHMMSS` suffix before being replaced.

## Script layout

- `install.sh` — main installer
- `scripts/setup-packages.sh` — package array and installation using `dnf`
- `scripts/setup-services.sh` — enables system and user services
- `scripts/setup-groups.sh` — configures user groups
- `scripts/setup-dns.sh` — optional Cloudflare DNS configuration
- `scripts/setup-zram.sh` — optional ZRAM configuration
- `scripts/setup-configs.sh` — copies dotfiles

## After installation

Log out and back in for group changes to take effect. If you switched to zsh, start a new login session. Verify optional DNS or ZRAM setup using the commands above.
