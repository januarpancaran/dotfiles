# Quick Start

## Before installing

On Arch Linux, first ensure that:

- `multilib` is enabled
- CachyOS repositories are installed and configured
- `paru` or `yay` is installed
- You have `sudo` access and an internet connection

The installer assumes these prerequisites are already in place; it does not install or configure them.

## Install

```bash
git clone https://github.com/januarpancaran/dotfiles.git
cd dotfiles
./install.sh
```

The script installs the packages listed in the `ARCH_PACKAGES` array in `scripts/setup-packages.sh`, including Bluetooth, the PipeWire/ALSA audio stack, Tela Circle Nord icons, and JetBrains Mono Nerd Font. It applies the included configuration, enables system services and PipeWire user services, configures the `docker` group, and prompts for optional Cloudflare DNS and for changing the login shell to zsh. It uses the existing AUR helper to update the system and install packages. Services are enabled but not started; reboot afterward.

## Optional DNS setup

When prompted, the DNS setup writes `cloudflare.conf`, creates `/etc/NetworkManager/conf.d/10-dns.conf` with `dns=systemd-resolved` and `rc-manager=symlink`, links `/etc/resolv.conf` to the systemd-resolved stub, and restarts NetworkManager. Verify with:

```bash
resolvectl status
```

## After installation

Log out and back in for the docker group change (and any shell change) to take effect.

## Run individual setup steps

Run these from the repository root. `ROOT_DIR` must be set because `copy_configs` reads it (normally `install.sh` sets it).

```bash
ROOT_DIR="$PWD"

# Install the packages from setup-packages.sh
source scripts/utils.sh
source scripts/setup-packages.sh
install_arch_packages

# Copy configs
source scripts/setup-configs.sh
copy_configs

# Configure DNS
source scripts/setup-dns.sh
setup_cloudflare_dns
```

Package selection is maintained in the `ARCH_PACKAGES` array in `scripts/setup-packages.sh`. Existing configs are backed up with a `.bak.YYYYMMDD_HHMMSS` suffix before replacement. See [README.md](README.md) for details.
