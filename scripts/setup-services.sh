#!/bin/bash

SERVICES=(
  bluetooth
  falcond
  NetworkManager
  systemd-resolved
  tuned
  tuned-ppd
)

enable_services() {
  echo "Enabling services..."

  local failed_services=()

  for service in "${SERVICES[@]}"; do
    echo "Enabling $service..."
    if ! enable_service "$service"; then
      echo "Warning: Failed to enable $service"
      failed_services+=("$service")
    fi
  done

  echo ""
  local current_dm
  current_dm="$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null || true)"
  if [ "$current_dm" != "/usr/lib/systemd/system/gdm.service" ]; then
    echo "Switching display manager to gdm (current: ${current_dm:-none})..."
  else
    echo "Enabling gdm..."
  fi
  if ! enable_service --force gdm; then
    echo "Warning: Failed to enable gdm"
    failed_services+=("gdm")
  fi

  echo ""
  echo "Setting default target to graphical.target..."
  if ! "$SUDO_CMD" systemctl set-default graphical.target; then
    echo "Warning: Failed to set default target to graphical.target"
    failed_services+=("graphical.target")
  fi

  if [ ${#failed_services[@]} -gt 0 ]; then
    echo ""
    echo "The following services failed to enable:"
    printf '%s\n' "${failed_services[@]}"
    echo "You may need to enable them manually later."
  fi
}

enable_user_services() {
  echo "Enabling user services..."

  local failed_services=()
  local service
  for service in pipewire.service pipewire-pulse.service wireplumber.service oo7-daemon.service gcr-ssh-agent.socket podman.socket; do
    if ! systemctl --user enable "$service"; then
      echo "Warning: Failed to enable user service $service"
      failed_services+=("$service")
    fi
  done

  if [ ${#failed_services[@]} -gt 0 ]; then
    echo "The following user services failed to enable:"
    printf '%s\n' "${failed_services[@]}"
  fi
}

enable_zram_service() {
  echo "Enabling ZRAM service..."
  if ! "$SUDO_CMD" systemctl enable systemd-zram-setup@zram0; then
    echo "Warning: Failed to enable ZRAM service"
    echo "Make sure zram-generator is installed and configured"
    return 1
  fi
  echo "ZRAM service enabled"
}
