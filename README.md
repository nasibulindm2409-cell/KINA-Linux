# KINA-Linux

KINA Linux — a modern Arch-based GNU/Linux distribution featuring Hyprland and i3 window managers, designed for everyday use, customization and gaming.

**Status: early draft, the installer and ISO have not been built or tested yet.**

## Layout
- `iso/profile`: archiso profile (based on upstream `releng`)
- `installer/calamares`: Calamares configuration and branding
- `iso/profile/airootfs/usr/local/bin/kina-hwdetect`: hardware/driver detection run at the end of installation
- `docs/THIRD-PARTY-LICENSES.md`: licenses of the proposed package set

## Credits
- Hyprland desktop configuration based on the dotfiles of Aw1ks: https://github.com/Aw1ks/dotfiles (used with the author's permission)
- illogical-impulse desktop packages by end-4: https://github.com/end-4/dots-hyprland (GPL-3.0)
- Arch Linux, archiso and Calamares and all other upstream projects

## Source code
Source for everything distributed in KINA images is available in this repository and in the upstream package sources.

## License
GPL-3.0, see `LICENSE`. Third-party components keep their own licenses.
