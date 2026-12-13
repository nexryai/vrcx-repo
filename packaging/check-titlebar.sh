#!/usr/bin/env bash
set -euo pipefail

deb=${1:?Application DEB required}
rpm=${2:?Application RPM required}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
theme=opt/VRCX/resources/titlebar/icons/Adwaita
desktop=usr/share/applications/VRCX.desktop

# Check what FPM actually shipped, including the generated desktop entry.
mkdir "$work"/{deb,rpm}
dpkg-deb --fsys-tarfile "$deb" | bsdtar -xf - -C "$work/deb" "$theme" "$desktop" 'usr/bin/vrcx'
bsdtar -xf "$rpm" -C "$work/rpm" "$theme" "$desktop" 'usr/bin/vrcx'
dpkg-deb --ctrl-tarfile "$deb" | bsdtar -xOf - '*postinst' > "$work/deb/scripts"
rpm -qp --scripts "$rpm" > "$work/rpm/scripts"

for root in "$work"/{deb,rpm}; do
    grep -Fxq 'Exec=/usr/bin/vrcx %U' "$root/$desktop"
    test -x "$root/usr/bin/vrcx"
    cmp "$(dirname "$0")/vrcx" "$root/usr/bin/vrcx"
    grep -Fxq "touch -r /$theme/icon-theme.cache /$theme" "$root/scripts"
    gtk-update-icon-cache --validate "$root/$theme"
    # Each of the four controls has two PNG names with embedded GdkPixdata.
    test "$(grep -ao GdkP "$root/$theme/icon-theme.cache" | wc -l)" -eq 8
done
