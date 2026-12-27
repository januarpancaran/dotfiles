# Quick Start

## Before installing

On Fedora Linux, first ensure that:

- **Both** RPM Fusion (Free and Nonfree) and Terra (`terra` and `terra-extras`) are enabled
- You have `sudo` access and an internet connection

The installer assumes these prerequisites are already in place; it does not configure RPM Fusion or Terra (it adds the Brave repository for `brave-origin` and the ONLYOFFICE repository for `onlyoffice-desktopeditors` automatically).

## Install

```bash
git clone https://github.com/januarpancaran/dotfiles.git
cd dotfiles
./install.sh
```

The script installs the packages listed in the `FEDORA_PACKAGES` array in `scripts/setup-packages.sh`, including Bluetooth, the PipeWire/ALSA audio stack, Podman (`podman-compose` and `podman-docker`), `tuned`/`tuned-ppd`, `falcond`, Colloid Pink Catppuccin icons, `qt6ct-kde` (built from upstream `qt6ct` with the AUR `qt6ct-shenanigans.patch`), and JetBrains Mono Nerd Font. It applies the included configuration, enables system services (including `falcond`, `tuned`, and `tuned-ppd`), force-enables `gdm` as the display manager, enables user services (PipeWire and `podman.socket`), configures the `falcond` group, and prompts for optional Cloudflare DNS, ZRAM, and changing the login shell to zsh. It uses `dnf` to update the system and install packages. Services are enabled but not started; reboot afterward.

## Optional DNS setup

When prompted, the DNS setup writes `/etc/systemd/resolved.conf.d/cloudflare.conf` and restarts `systemd-resolved` (Fedora already uses the stub resolver by default). Verify with:

```bash
resolvectl status
```

## After installation

Log out and back in for the group change (and any shell change) to take effect. If you enabled ZRAM, verify it with:

```bash
swapon --show
```

## Run individual setup steps

Run these from the repository root. `ROOT_DIR` must be set because `copy_configs` reads it (normally `install.sh` sets it).

```bash
ROOT_DIR="$PWD"

# Install the packages from setup-packages.sh
source scripts/utils.sh
source scripts/setup-packages.sh
install_fedora_packages

# Copy configs
source scripts/setup-configs.sh
copy_configs

# Configure DNS
source scripts/setup-dns.sh
setup_cloudflare_dns

# Configure ZRAM
source scripts/setup-services.sh
source scripts/setup-zram.sh
setup_zram
```

Package selection is maintained in the `FEDORA_PACKAGES` array in `scripts/setup-packages.sh`. Existing configs are backed up with a `.bak.YYYYMMDD_HHMMSS` suffix before replacement. See [README.md](README.md) for details.
