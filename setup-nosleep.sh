#!/usr/bin/env bash
set -euo pipefail

echo "=== Disable Sleep/Suspend ==="
echo "Preventing the system from sleeping so NextCloud stays available."
echo ""

# Mask all sleep-related systemd targets
echo "Masking sleep targets..."
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target

# Disable GNOME auto-suspend if gsettings is available
if command -v gsettings &>/dev/null; then
    echo "Disabling GNOME auto-suspend on AC and battery..."
    gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing' 2>/dev/null || true
    gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-battery-type 'nothing' 2>/dev/null || true
fi

echo ""
echo "=== Verifying ==="

# Check that sleep targets are masked
ALL_MASKED=true
for target in sleep.target suspend.target hibernate.target hybrid-sleep.target; do
    STATUS=$(systemctl is-enabled "$target" 2>/dev/null || true)
    if [[ "$STATUS" == "masked" ]]; then
        echo "  $target: masked (OK)"
    else
        echo "  $target: $STATUS (PROBLEM — expected 'masked')"
        ALL_MASKED=false
    fi
done

echo ""
if [[ "$ALL_MASKED" == true ]]; then
    echo "Done! All sleep targets are masked. This machine will not auto-suspend."
else
    echo "WARNING: Some targets were not masked. Check the output above."
fi
