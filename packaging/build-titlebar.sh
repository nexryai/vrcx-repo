#!/bin/sh
set -eu

# GTK 3 can read embedded pixels without spawning Glycin inside Landguard.
# Use Adwaita's symbolic/ui directory so the system theme still supplies
# index.theme and every icon other than the four window controls.
theme=${1:?Output directory required}/icons/Adwaita
mkdir -p "$theme/symbolic/ui"

render() {
    icon="$theme/symbolic/ui/window-$1-symbolic"
    rsvg-convert -o "$icon.png" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16">
  <path fill="none" stroke="black" stroke-width="2" d="$2"/>
</svg>
SVG
    # GTK uses the symbolic name for recoloring and the plain PNG for cache lookup.
    cp "$icon.png" "$icon.symbolic.png"
}

render minimize 'M3 12h10'
render maximize 'M3 3h10v10H3z'
render restore 'M3 6h7v7H3z M5 3h8v8'
render close 'M3 3l10 10 M13 3L3 13'

gtk-update-icon-cache --ignore-theme-index --include-image-data "$theme"
gtk-update-icon-cache --validate "$theme"
