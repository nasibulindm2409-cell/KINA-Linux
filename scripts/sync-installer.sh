#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"
A="$R/iso/profile/airootfs"
mkdir -p "$A/etc/calamares/modules" "$A/usr/share/calamares/branding/kina"
rsync -a --delete "$R/installer/calamares/modules/" "$A/etc/calamares/modules/"
install -m644 "$R/installer/calamares/settings.conf" "$A/etc/calamares/settings.conf"
rsync -a --delete "$R/installer/calamares/branding/kina/" "$A/usr/share/calamares/branding/kina/"
echo "installer config synced into airootfs"
