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

  echo "Creating NetworkManager DNS configuration..."
  "$SUDO_CMD" mkdir -p /etc/NetworkManager/conf.d
  "$SUDO_CMD" tee /etc/NetworkManager/conf.d/10-dns.conf > /dev/null <<'EOF'
[main]
dns=systemd-resolved
rc-manager=symlink
EOF

  echo "Linking the systemd-resolved stub resolver..."
  "$SUDO_CMD" ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf

  echo "Restarting NetworkManager..."
  "$SUDO_CMD" systemctl restart NetworkManager

  echo "Cloudflare DNS with DNS-over-TLS configured successfully."
}
