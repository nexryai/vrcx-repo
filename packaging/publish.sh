#!/usr/bin/env bash
set -euo pipefail

packages_dir=${1:?Package directory required}
site_dir=${2:?Pages output directory required}
: "${REPOSITORY_GPG_KEY:?OpenPGP private key required}"

export GNUPGHOME
GNUPGHOME=$(mktemp -d)
trap 'gpgconf --kill all || :; rm -rf "$GNUPGHOME"' EXIT

# RPM also invokes GnuPG with this home directory.
(
    umask 077
    printf 'batch\npinentry-mode loopback\n' > "$GNUPGHOME/gpg.conf"
    if [[ -n ${REPOSITORY_GPG_PASSPHRASE:-} ]]; then
        if [[ $REPOSITORY_GPG_PASSPHRASE == *$'\n'* ]]; then
            echo 'REPOSITORY_GPG_PASSPHRASE must be a single line.' >&2
            exit 1
        fi
        printf '%s\n' "$REPOSITORY_GPG_PASSPHRASE" > "$GNUPGHOME/passphrase"
        printf 'passphrase-file %s\n' "$GNUPGHOME/passphrase" >> "$GNUPGHOME/gpg.conf"
    fi
)
unset REPOSITORY_GPG_PASSPHRASE

printf '%s\n' "$REPOSITORY_GPG_KEY" | gpg --batch --import
unset REPOSITORY_GPG_KEY
fingerprint=$(gpg --batch --with-colons --list-secret-keys | awk -F: '
    $1 == "sec" { primary = 1 }
    $1 == "fpr" && primary { print $10; primary = 0 }
')
if [[ ! $fingerprint =~ ^[0-9A-F]{40}$ ]]; then
    echo 'Import exactly one OpenPGP signing key.' >&2
    exit 1
fi

app_debs=("$packages_dir"/vrcx-*-amd64.deb)
landguard_debs=("$packages_dir"/vrcx-landguard_*_all.deb)
app_rpms=("$packages_dir"/vrcx-*-x86_64.rpm)
policy_rpms=("$packages_dir"/vrcx-selinux-*.noarch.rpm)
landguard_rpms=("$packages_dir"/vrcx-landguard-*.noarch.rpm)
for package_list in app_debs landguard_debs app_rpms policy_rpms landguard_rpms; do
    declare -n packages="$package_list"
    if [[ ${#packages[@]} != 1 || ! -f ${packages[0]} ]]; then
        echo "Expected one package for $package_list." >&2
        exit 1
    fi
done
[[ $(dpkg-deb -f "${app_debs[0]}" Package Architecture) == $'Package: vrcx\nArchitecture: amd64' ]]
[[ $(dpkg-deb -f "${landguard_debs[0]}" Package Architecture) == $'Package: vrcx-landguard\nArchitecture: all' ]]
[[ $(dpkg-deb -f "${app_debs[0]}" Version) == "$(dpkg-deb -f "${landguard_debs[0]}" Version)" ]]
[[ $(rpm -qp --qf '%{NAME} %{ARCH}' "${app_rpms[0]}") == 'vrcx x86_64' ]]
[[ $(rpm -qp --qf '%{NAME} %{ARCH}' "${policy_rpms[0]}") == 'vrcx-selinux noarch' ]]
[[ $(rpm -qp --qf '%{NAME} %{ARCH}' "${landguard_rpms[0]}") == 'vrcx-landguard noarch' ]]
[[ $(rpm -qp --qf '%{VERSION}-%{RELEASE}' "${app_rpms[0]}") == "$(rpm -qp --qf '%{VERSION}-%{RELEASE}' "${policy_rpms[0]}")" ]]
[[ $(rpm -qp --qf '%{VERSION}-%{RELEASE}' "${app_rpms[0]}") == "$(rpm -qp --qf '%{VERSION}-%{RELEASE}' "${landguard_rpms[0]}")" ]]

mkdir -p "$site_dir/apt/pool/main/v/vrcx" "$site_dir/apt/dists/stable/main/binary-amd64" "$site_dir/rpm"
cp "${app_debs[0]}" "${landguard_debs[0]}" "$site_dir/apt/pool/main/v/vrcx/"
gpg --batch --armor --export "$fingerprint" > "$site_dir/vrcx-archive-key.asc"

(
    cd "$site_dir/apt"
    index=dists/stable/main/binary-amd64/Packages
    apt-ftparchive packages pool > "$index"
    gzip -n -c "$index" > "$index.gz"
    release=$(apt-ftparchive \
        -o APT::FTPArchive::Release::Origin=VRCX \
        -o APT::FTPArchive::Release::Label=VRCX \
        -o APT::FTPArchive::Release::Suite=stable \
        -o APT::FTPArchive::Release::Codename=stable \
        -o APT::FTPArchive::Release::Architectures=amd64 \
        -o APT::FTPArchive::Release::Components=main \
        release dists/stable)
    printf '%s\n' "$release" > dists/stable/Release
    gpg --batch --local-user "$fingerprint" --clearsign \
        --output dists/stable/InRelease dists/stable/Release
)

mkdir "$GNUPGHOME/rpmdb"
rpmkeys --dbpath "$GNUPGHOME/rpmdb" --import "$site_dir/vrcx-archive-key.asc"
for package in "${app_rpms[0]}" "${policy_rpms[0]}" "${landguard_rpms[0]}"; do
    rpm_file="$site_dir/rpm/${package##*/}"
    cp "$package" "$rpm_file"
    rpmsign --define "_gpg_name $fingerprint" --define '__gpg /usr/bin/gpg' --addsign "$rpm_file"
    rpmkeys --dbpath "$GNUPGHOME/rpmdb" --checksig "$rpm_file"
done
createrepo_c "$site_dir/rpm"
gpg --batch --local-user "$fingerprint" --armor --detach-sign "$site_dir/rpm/repodata/repomd.xml"
