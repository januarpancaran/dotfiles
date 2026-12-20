#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="$ROOT_DIR/scripts"

# Source all setup scripts
source "$SCRIPTS_DIR/utils.sh"
source "$SCRIPTS_DIR/setup-packages.sh"
source "$SCRIPTS_DIR/setup-services.sh"
source "$SCRIPTS_DIR/setup-tlp.sh"
source "$SCRIPTS_DIR/setup-groups.sh"
source "$SCRIPTS_DIR/setup-dns.sh"
source "$SCRIPTS_DIR/setup-configs.sh"

print_header() {
  echo "================================================"
  echo "  Dotfiles Installation Script"
  echo "  Fedora Linux"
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
  echo "✓ TLP configured"
  echo "✓ User groups configured"
  echo "✓ Configuration files copied"
  echo ""
  echo "================================================"
  echo "  Post-Installation Steps"
  echo "================================================"
  echo ""
  echo "1. LOGOUT and LOGIN again for group changes to take effect"
  echo "2. Reboot to start enabled services and apply group changes."
  echo "3. If you configured DNS, verify with: resolvectl status"
  echo "4. Source your shell config:"
  echo "   - For bash: source ~/.bashrc"
  echo "   - For zsh:  source ~/.zshrc"
  echo ""
  echo "Installation finished!"
}

main() {
  print_header

  install_fedora_packages

  echo ""
  enable_services

  echo ""
  setup_tlp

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

  echo ""
  change_shell

  print_summary
}

main "$@"
