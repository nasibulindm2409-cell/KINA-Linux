#!/usr/bin/env bash
set -euo pipefail
[ "$EUID" -eq 0 ] || { echo "run with sudo"; exit 1; }
R="$(cd "$(dirname "$0")/.." && pwd)"
OWNER="${SUDO_USER:-root}"
HOME_DIR="$(getent passwd "$OWNER" | cut -d: -f6)"
WORK="${KINA_WORK:-$HOME_DIR/kina-work}"
LOCALREPO="${KINA_LOCALREPO:-$WORK/localrepo}"
PROFILE="$WORK/profile-build"
if findmnt -R -n -o TARGET | grep -q "^$WORK"; then echo "mounts inside $WORK, aborting"; exit 1; fi
sudo -u "$OWNER" "$R/scripts/sync-installer.sh"
rm -rf "$WORK/archiso-work" "$PROFILE"
mkdir -p "$WORK/out"
rsync -a --delete "$R/iso/profile/" "$PROFILE/"
[ "${KINA_FAST:-0}" = 1 ] && sed -i "s|^airootfs_image_tool_options=.*|airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '12' '-b' '1M')|" "$PROFILE/profiledef.sh"
sed -i "s|@LOCALREPO@|$LOCALREPO|" "$PROFILE/pacman.conf"
mkarchiso -v -w "$WORK/archiso-work" -o "$WORK/out" "$PROFILE" 2>&1 | tee "$WORK/mkarchiso.log"
chown -R "$OWNER": "$WORK/out"
