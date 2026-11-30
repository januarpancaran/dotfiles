#!/bin/bash

setup_zram() {
  echo "Configuring ZRAM..."

  echo "Creating ZRAM configuration..."
  "$SUDO_CMD" tee /etc/systemd/zram-generator.conf > /dev/null <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
EOF

  echo ""
  echo "ZRAM configured successfully!"
  echo "Configuration: /etc/systemd/zram-generator.conf"
  echo "  - Size: 50% of RAM"
  echo "  - Compression: zstd"
  echo "  - Priority: 100"
  echo ""
  echo "Reloading systemd to discover the generated ZRAM unit..."
  "$SUDO_CMD" systemctl daemon-reload
  echo "Enabling ZRAM service..."

  if enable_zram_service; then
    echo "ZRAM service is enabled and will start after reboot"
  else
    echo "ZRAM service could not be enabled; check the warning above"
  fi
}
