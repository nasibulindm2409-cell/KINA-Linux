# KINA-Linux

KINA (KINA Is Not Arch) is an Arch-based GNU/Linux distribution with two Hyprland profiles and i3, plus the Calamares installer.

## Profiles
- Hyprland end4 (Illogical Impulse)
- Hyprland Aw1ks (Lua config)
- i3 (Keyitdev config)

## Repository layout
- `profile/` - archiso profile
- `rebuild.sh` - ISO build script


## Building
The build needs a local package repository (`[kina-local]` in `profile/pacman.conf`) that is not stored in git.
Before building, change the `/home/dmitriy/kina-work` paths in `profile/pacman.conf` and `rebuild.sh` to your own.

## Credits
- Illogical Impulse by end-4: https://github.com/end-4/dots-hyprland
- Hyprland Aw1ks config by Aw1ks, TikTok: https://www.tiktok.com/@m1kari1
- i3, polybar and rofi configs by Keyitdev (GPL-3.0): https://github.com/Keyitdev/dotfiles
- rofi themes originally by Aditya Shakya: https://github.com/adi1090x
- Other bundled dotfiles and wallpapers belong to their respective authors.

## Packages expected in kina-local
- adw-gtk-theme-git
- breeze-plus
- calamares
- darkly-bin
- gtksourceviewmm
- hyprmod
- illogical-impulse-audio
- illogical-impulse-backlight
- illogical-impulse-basic
- illogical-impulse-bibata-modern-classic-bin
- illogical-impulse-fonts-themes
- illogical-impulse-hyprland
- illogical-impulse-kde
- illogical-impulse-microtex-git
- illogical-impulse-portal
- illogical-impulse-python
- illogical-impulse-quickshell-git
- illogical-impulse-screencapture
- illogical-impulse-toolkit
- illogical-impulse-widgets
- msi-ec-dkms-git
- otf-space-grotesk
- python-hyprland-config
- python-hyprland-monitors
- python-hyprland-schema
- python-hyprland-socket
- python-hyprland-state
- qt6-avif-image-plugin
- ttf-material-symbols-variable-git
- ttf-readex-pro
- ttf-rubik-vf
- ttf-twemoji
- wlogout
