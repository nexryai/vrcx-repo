# VRCX Linux packages

Install the official stable release of VRCX, a friend management tool for VRChat, on x86_64 Linux. Use APT on Debian or Ubuntu and DNF on Fedora.

VRCX requires Landguard and a Linux kernel with Landlock ABI 3 or later (Linux 6.2 or later). Add the Landguard package repository first. [Landguard installation guide](https://github.com/nexryai/landguard#readme)

## Debian and Ubuntu (APT)

These packages support Debian 12 and 13 and Ubuntu 24.04. Debian 12's default kernel needs to be upgraded to meet the Landlock requirement. Add the signing key and package repository, then install VRCX.

```sh
curl -fLO https://nexryai.github.io/vrcx-repo/vrcx-archive-key.asc
sudo install -D -m 0644 vrcx-archive-key.asc /etc/apt/keyrings/vrcx-archive-key.asc
echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/vrcx-archive-key.asc] https://nexryai.github.io/vrcx-repo/apt stable main' \
  | sudo tee /etc/apt/sources.list.d/vrcx.list
sudo apt update
sudo apt install vrcx
```

The package includes an AppArmor profile. The installer loads it if AppArmor is enabled.

To update, run `sudo apt update && sudo apt install --only-upgrade vrcx`. To uninstall, run `sudo apt remove vrcx`.

## Fedora (DNF)

On Fedora 44 or 45, add the package repository and install VRCX and its SELinux policy. Accept the signing key when DNF prompts you to import it.

```sh
sudo tee /etc/yum.repos.d/vrcx.repo >/dev/null <<'EOF_REPO'
[vrcx]
name=VRCX
baseurl=https://nexryai.github.io/vrcx-repo/rpm
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://nexryai.github.io/vrcx-repo/vrcx-archive-key.asc
EOF_REPO
sudo dnf install vrcx vrcx-selinux
```

If you have used VRCX before, restore the SELinux labels on its existing settings and cache directories before launching it for the first time after installing the policy.

```sh
for dir in "$HOME/.config/VRCX" "$HOME/.cache/VRCX" "$HOME/.local/share/VRCX"; do
  if [ -d "$dir" ]; then sudo restorecon -R "$dir"; fi
done
```

To let VRCX read existing VRChat logs and detect the Steam library and Proton settings, restore the labels for your Steam installation. VRCX reads the VRChat section of Proton's `user.reg` for preferences and backups. Run the following after installing or updating the SELinux policy, or after Steam recreates these paths.

```sh
for steam in "$HOME/.local/share/Steam" \
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam" \
    "$HOME/.steam/debian-installation"; do
  logs="$steam/steamapps/compatdata/438100/pfx/drive_c/users/steamuser/AppData/LocalLow/VRChat/VRChat"
  for path in "$steam/config/libraryfolders.vdf" "$steam/config/config.vdf" "$steam/steamapps/compatdata/438100/pfx/user.reg" "$logs" "$logs"/output_log_*.txt; do
    if [ -e "$path" ]; then sudo restorecon "$path"; fi
  done
done
```

To update, run `sudo dnf upgrade --refresh vrcx vrcx-selinux`. To uninstall, run `sudo dnf remove vrcx vrcx-selinux`.

## Launch VRCX

Open **VRCX** from your application menu or run `vrcx` in a terminal, then sign in with your VRChat account. VRCX runs natively on Wayland in a Wayland session.

The sandbox allows access to VRCX data and specific VRChat paths. If you use a custom directory, add a local rule limited to that directory. The `vrcx-landguard` package installs the Landguard profile at `/etc/landguard/rules.d/app.vrcx.yaml`. Add local AppArmor rules in `/etc/apparmor.d/local/opt.VRCX.VRCX`.
