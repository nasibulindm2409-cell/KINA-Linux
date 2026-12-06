# KINA installer (DRAFT, untested)

Calamares configuration skeleton for the KINA live ISO.
- `calamares/settings.conf`: module sequence
- `calamares/modules/unpackfs.conf`: unpacks the archiso airootfs.sfs
- `calamares/branding/kina`: branding (logo.png must be provided)

Status: not yet built or tested in a VM. The archiso profile in `iso/profile`
is a copy of the upstream `releng` profile (GPL-3.0-or-later, from the archiso
package) with the name and publisher changed to KINA.
