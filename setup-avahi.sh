#!/usr/bin/env bash
set -euo pipefail

# Load configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ ! -f "$SCRIPT_DIR/.env" ]]; then
    echo "ERROR: .env file not found in $SCRIPT_DIR"
    exit 1
fi
source "$SCRIPT_DIR/.env"

echo "=== NextCloud Avahi/mDNS Setup ==="
echo "Hostname: ${NEXTCLOUD_HOSTNAME}"
echo "Port:     ${NEXTCLOUD_PORT}"
echo ""

# Install avahi if not present
if ! rpm -q avahi &>/dev/null; then
    echo "Installing avahi..."
    sudo dnf install -y avahi
fi

# Set the system hostname
echo "Setting hostname to '${NEXTCLOUD_HOSTNAME}'..."
sudo hostnamectl set-hostname "${NEXTCLOUD_HOSTNAME}"

# Create Avahi service file so NextCloud is advertised on the network
AVAHI_SERVICE_FILE="/etc/avahi/services/nextcloud.service"
echo "Writing Avahi service file to ${AVAHI_SERVICE_FILE}..."
sudo tee "$AVAHI_SERVICE_FILE" > /dev/null <<EOF
<?xml version="1.0" standalone='no'?>
<!DOCTYPE service-group SYSTEM "avahi-service.dtd">
<service-group>
  <name>NextCloud on ${NEXTCLOUD_HOSTNAME}</name>
  <service>
    <type>_http._tcp</type>
    <port>${NEXTCLOUD_PORT}</port>
  </service>
</service-group>
EOF

# Enable and restart avahi-daemon
echo "Enabling and restarting avahi-daemon..."
sudo systemctl enable --now avahi-daemon
sudo systemctl restart avahi-daemon

echo ""
echo "Done! NextCloud will be discoverable at:"
echo "  http://${NEXTCLOUD_HOSTNAME}.local:${NEXTCLOUD_PORT}"
