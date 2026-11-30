#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="$ROOT_DIR/scripts"

# Source all setup scripts
source "$SCRIPTS_DIR/utils.sh"
source "$SCRIPTS_DIR/setup-packages.sh"


source "$SCRIPTS_DIR/setup-dracula-gtk4.sh"

source "$SCRIPTS_DIR/setup-services.sh"
source "$SCRIPTS_DIR/setup-groups.sh"
source "$SCRIPTS_DIR/setup-dns.sh"
source "$SCRIPTS_DIR/setup-zram.sh"
source "$SCRIPTS_DIR/setup-configs.sh"

print_header() {
  echo "================================================"
  echo "  Dotfiles Installation Script"
  echo "  Arch Linux"
  echo "================================================"
  echo ""
}

print_summary() {
  echo ""
  echo "================================================"
  echo "  Installation Summary"
  echo "================================================"
  echo ""
  echo "✓ Packages installed"
  echo "✓ Services enabled"
  echo "✓ User groups configured"
  echo "✓ Configuration files copied"
  echo ""
  echo "================================================"
  echo "  Post-Installation Steps"
  echo "================================================"
  echo ""
  echo "1. LOGOUT and LOGIN again for group changes to take effect"
  echo "2. If you enabled ZRAM, verify with: swapon --show"
  echo "3. Reboot to start enabled services and apply group changes."
  echo "4. If you configured DNS, verify with: resolvectl status"
  echo "5. Source your shell config:"
  echo "   - For bash: source ~/.bashrc"
  echo "   - For zsh:  source ~/.zshrc"
  echo ""
  echo "Installation finished!"
}

main() {
  print_header

  install_arch_packages

  echo ""
  setup_dracula_gtk4


  echo ""
  enable_services

  echo ""
  enable_user_services

  echo ""
  add_user_groups

  echo ""
  copy_configs

  echo ""
  echo "================================================"
  echo "  Optional Configurations"
  echo "================================================"
  echo ""

  user_choice "Cloudflare DNS configuration" setup_cloudflare_dns
  user_choice "ZRAM configuration" setup_zram

  echo ""
  change_shell

  print_summary
}

main "$@"
