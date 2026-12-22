#!/usr/bin/env bash
[ "$EUID" -eq 0 ] || { echo "запусти через sudo"; exit 1; }
W=/home/dmitriy/kina-work
systemctl is-active --quiet kina-mkarchiso3 && { echo "сборка уже идёт"; exit 0; }
rm -rf $W/archiso-work
: > $W/mkarchiso-new.log
systemd-run --unit=kina-mkarchiso3 --collect \
  -p StandardOutput=append:$W/mkarchiso-new.log -p StandardError=inherit \
  bash -c "mkarchiso -v -w $W/archiso-work -o $W/out $W/profile-build; rc=\$?; echo MKARCHISO_EXIT=\$rc; chown -R dmitriy:dmitriy $W/out; exit \$rc"
sleep 5
systemctl is-active kina-mkarchiso3
tail -n 3 $W/mkarchiso-new.log
