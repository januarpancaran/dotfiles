#!/bin/bash

setup_cloudflare_dns() {
  echo "Configuring Cloudflare DNS with DNS-over-TLS..."

  echo "Creating systemd-resolved configuration..."
  "$SUDO_CMD" mkdir -p /etc/systemd/resolved.conf.d
  "$SUDO_CMD" tee /etc/systemd/resolved.conf.d/cloudflare.conf > /dev/null <<'EOF'
[Resolve]
DNS=1.1.1.1#one.one.one.one 1.0.0.1#one.one.one.one 2606:4700:4700::1111#one.one.one.one 2606:4700:4700::1001#one.one.one.one
FallbackDNS=
Domains=~.
DNSOverTLS=yes
EOF

  echo "Restarting systemd-resolved..."
  "$SUDO_CMD" systemctl restart systemd-resolved

  echo "Cloudflare DNS with DNS-over-TLS configured successfully."
}
