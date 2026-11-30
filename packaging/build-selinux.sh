#!/usr/bin/env bash
set -euo pipefail

packages_dir=${1:?Package directory required}
policy_dir=$(realpath "$(dirname "$0")/selinux")
app_rpms=("$packages_dir"/vrcx-*-x86_64.rpm)
if [[ ${#app_rpms[@]} != 1 || ! -f ${app_rpms[0]} ]]; then
    echo 'Expected one VRCX application RPM.' >&2
    exit 1
fi
read -r version release < <(rpm -qp --qf '%{VERSION} %{RELEASE}\n' "${app_rpms[0]}")
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT
rpmbuild -bb "$policy_dir/vrcx-selinux.spec" \
    --define "_topdir $work_dir" --define "_sourcedir $policy_dir" \
    --define "vrcx_version $version" --define "vrcx_release $release"
mv "$work_dir"/RPMS/noarch/vrcx-selinux-*.rpm "$packages_dir"/
