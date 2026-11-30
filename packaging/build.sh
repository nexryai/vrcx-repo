#!/usr/bin/env bash
set -euo pipefail

output_dir=${1:?Output directory required}
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

mkdir -p "$output_dir"
output_dir=$(realpath "$output_dir")
script_dir=$(realpath "$(dirname "$0")")

sh "$script_dir/apparmor/render-profile" "$script_dir/apparmor/vrcx.rules" 4.0 > "$work_dir/vrcx.profile"
apparmor_parser --skip-kernel-load --skip-read-cache "$work_dir/vrcx.profile"

release_tag=$(node "$script_dir/latest-release.cjs")
release_ref="refs/tags/$release_tag"
git check-ref-format "$release_ref"
git init --quiet "$work_dir/source"
cd "$work_dir/source"
git fetch --quiet --depth 1 https://github.com/vrcx-team/VRCX.git "$release_ref"
git checkout --quiet --detach FETCH_HEAD
printf 'Building %s at %s\n' "$release_tag" "$(git rev-parse HEAD)"

npm ci
npm run prod
dotnet build Dotnet/VRCX-Electron.csproj -c Release -p:Platform=x64 --runtime linux-x64
node build-scripts/download-dotnet-runtime.js --arch=x64
node build-scripts/patch-package-version.js
touch .no-updater
./node_modules/.bin/electron-builder --config "$script_dir/electron-builder.config.cjs" --linux deb rpm --x64 --publish never

mv build/*.deb build/*.rpm "$output_dir"/
