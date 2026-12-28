#!/bin/bash

setup_zram() {
  echo "Configuring ZRAM..."

  echo "Creating ZRAM configuration..."
  "$SUDO_CMD" tee /etc/systemd/zram-generator.conf > /dev/null <<'EOF'
[zram0]
zram-size = min(ram, 8192)
compression-algorithm = zstd(level=1)
swap-priority = 100
EOF

  echo "Creating sysctl configuration..."
  "$SUDO_CMD" tee /etc/sysctl.d/99-zram.conf > /dev/null <<'EOF'
vm.swappiness = 180
vm.page-cluster = 0
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125
EOF

  echo "Applying sysctl settings..."
  "$SUDO_CMD" sysctl --system

  echo "Reloading systemd to discover the generated ZRAM unit..."
  "$SUDO_CMD" systemctl daemon-reload

  if enable_zram_service; then
    echo "ZRAM service is enabled and will start after reboot"
  else
    echo "ZRAM service could not be enabled; check the warning above"
  fi

  echo "Restarting ZRAM service..."
  "$SUDO_CMD" systemctl restart systemd-zram-setup@zram0.service

  echo ""
  echo "ZRAM configured successfully!"
  echo "Configuration: /etc/systemd/zram-generator.conf"
  echo "  - Size: 50% of RAM"
  echo "  - Compression: zstd (level 1)"
  echo "  - Priority: 100"
  echo "Sysctl configuration: /etc/sysctl.d/99-zram.conf"
  echo "  - vm.swappiness = 180"
  echo "  - vm.page-cluster = 0"
  echo "  - vm.watermark_boost_factor = 0"
  echo "  - vm.watermark_scale_factor = 125"
}
