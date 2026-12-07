#!/usr/bin/env bash
# kina-hwdetect: detect hardware and install matching drivers.
# Runs inside the installed system (Calamares shellprocess, chroot).
# Usage: kina-hwdetect [--dry-run]
set -u

DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1

pkgs=()
add() { pkgs+=("$@"); }
log() { echo "[kina-hwdetect] $*"; }

pci=$(lspci -nn 2>/dev/null)
gpus=$(grep -Ei 'VGA|3D|Display' <<<"$pci")
vendor=$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null)
virt=$(systemd-detect-virt 2>/dev/null)
cpu=$(awk '/vendor_id/{print $3; exit}' /proc/cpuinfo)
has_nv=0

# CPU microcode
case "$cpu" in
  GenuineIntel) add intel-ucode ;;
  AuthenticAMD) add amd-ucode ;;
esac

# Virtual machines: guest tools only
case "$virt" in
  kvm|qemu) add qemu-guest-agent spice-vdagent ;;
  oracle) add virtualbox-guest-utils ;;
  vmware) add open-vm-tools ;;
esac

if [ "$virt" = "none" ]; then
  grep -qi 'Intel' <<<"$gpus" && add mesa vulkan-intel intel-media-driver
  grep -Eqi 'AMD|\bATI\b|Advanced Micro' <<<"$gpus" && add mesa vulkan-radeon
  if grep -qi 'NVIDIA' <<<"$gpus"; then
    # nvidia-open supports Turing (GTX 16xx / RTX 20xx) and newer
    if grep -Ei 'NVIDIA' <<<"$gpus" | grep -Eqi 'TU1|GA1|AD1|GB[0-9]|RTX|GTX 16'; then
      has_nv=1
      add nvidia-open nvidia-utils nvidia-settings
      grep -Eqi 'Intel|AMD|\bATI\b|Advanced Micro' <<<"$gpus" && add nvidia-prime
    else
      log "NVIDIA GPU older than Turing: legacy driver not supported yet, keeping nouveau"
    fi
  fi
  # MSI laptops: embedded controller driver
  case "$vendor" in *Micro-Star*|*MSI*) add msi-ec-dkms-git linux-headers ;; esac
fi

if [ "${#pkgs[@]}" -eq 0 ]; then
  log "nothing to install"
  exit 0
fi
mapfile -t pkgs < <(printf '%s\n' "${pkgs[@]}" | sort -u)
log "virt=$virt vendor=$vendor cpu=$cpu"
log "packages: ${pkgs[*]}"
[ "$DRY" -eq 1 ] && exit 0

pacman -S --needed --noconfirm "${pkgs[@]}" || { log "install failed"; exit 1; }

if [ "$has_nv" -eq 1 ] && ! grep -q 'nvidia-drm.modeset=1' /etc/default/grub; then
  sed -i 's/^\(GRUB_CMDLINE_LINUX_DEFAULT="[^"]*\)"/\1 nvidia-drm.modeset=1"/' /etc/default/grub
  grub-mkconfig -o /boot/grub/grub.cfg
fi
mkinitcpio -P
