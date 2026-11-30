#!/usr/bin/env bash
set -euo pipefail

packages_dir=${1:?Package directory required}
policy_dir=$(realpath "$(dirname "$0")/landguard")
app_debs=("$packages_dir"/vrcx-*-amd64.deb)
app_rpms=("$packages_dir"/vrcx-*-x86_64.rpm)
if [[ ${#app_debs[@]} != 1 || ! -f ${app_debs[0]} || ${#app_rpms[@]} != 1 || ! -f ${app_rpms[0]} ]]; then
    echo 'Expected one VRCX application DEB and one VRCX application RPM.' >&2
    exit 1
fi

deb_version=$(dpkg-deb -f "${app_debs[0]}" Version)
read -r rpm_version rpm_release < <(rpm -qp --qf '%{VERSION} %{RELEASE}\n' "${app_rpms[0]}")
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

profile=/etc/landguard/rules.d/app.vrcx.yaml
install -Dm0644 "$policy_dir/app.vrcx.yaml" "$work_dir/deb$profile"
mkdir "$work_dir/deb/DEBIAN"
printf '%s\n' "$profile" > "$work_dir/deb/DEBIAN/conffiles"
cat > "$work_dir/deb/DEBIAN/control" <<CONTROL
Package: vrcx-landguard
Version: $deb_version
Architecture: all
Section: utils
Priority: optional
Depends: landguard (>= 0.1.0)
Breaks: vrcx (<< $deb_version)
Replaces: vrcx (<< $deb_version)
Maintainer: nexryai <nexryai@sda1.net>
Description: Landlock profile for VRCX
 Filesystem access policy for launching VRCX with Landguard.
CONTROL
dpkg-deb --root-owner-group --build "$work_dir/deb" "$packages_dir/vrcx-landguard_${deb_version}_all.deb"

rpmbuild -bb "$policy_dir/vrcx-landguard.spec" \
    --define "_topdir $work_dir/rpm" --define "_sourcedir $policy_dir" \
    --define "vrcx_version $rpm_version" --define "vrcx_release $rpm_release"
mv "$work_dir"/rpm/RPMS/noarch/vrcx-landguard-*.rpm "$packages_dir"/
