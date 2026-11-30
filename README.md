# VRCX の Linux パッケージ

VRChat のフレンド管理ツール VRCX の公式安定版を、64 ビット Intel・AMD (x86_64) の Linux にインストールできます。Debian・Ubuntu では APT、Fedora では DNF を使います。

VRCX の起動には Landguard と、Landlock ABI 3 を有効にした Linux 6.2 以降のカーネルが必要です。先に Landguard の配布リポジトリを登録してください。[Landguard のインストール手順](https://github.com/nexryai/landguard#readme)

## Debian・Ubuntu (APT)

次のコマンドで公開鍵と配布リポジトリを登録し、VRCX をインストールします。Debian 12・13、Ubuntu 24.04 向けです。Debian 12 の標準カーネルを使用している場合は、先に上記のカーネル要件を満たしてください。

```sh
curl -fLO https://nexryai.github.io/vrcx-repo/vrcx-archive-key.asc
sudo install -D -m 0644 vrcx-archive-key.asc /etc/apt/keyrings/vrcx-archive-key.asc
echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/vrcx-archive-key.asc] https://nexryai.github.io/vrcx-repo/apt stable main' \
  | sudo tee /etc/apt/sources.list.d/vrcx.list
sudo apt update
sudo apt install vrcx
```

パッケージには AppArmor のプロファイルが含まれます。システムで AppArmor が有効なら、インストール時にプロファイルが読み込まれます。

更新するには `sudo apt update && sudo apt install --only-upgrade vrcx`、削除するには `sudo apt remove vrcx` を実行します。

## Fedora (DNF)

Fedora 44 で配布リポジトリを登録し、VRCX と SELinux ポリシーをインストールします。DNF が署名鍵の取り込みを確認したら承認します。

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

以前の VRCX 設定を引き継ぐ場合は、初回起動前に既存の設定・キャッシュに SELinux ラベルを付けます。

```sh
for dir in "$HOME/.config/VRCX" "$HOME/.cache/VRCX" "$HOME/.local/share/VRCX"; do
  if [ -d "$dir" ]; then sudo restorecon -R "$dir"; fi
done
```

VRChat のログを読み込むには、Steam のライブラリ設定ファイル `config/libraryfolders.vdf` と、VRChat が使う `steamapps/compatdata/438100` に `sudo restorecon -R` を実行します。ホームディレクトリ内の標準的な配置では、ポリシーが必要なファイルにラベルを割り当てます。

更新するには `sudo dnf upgrade --refresh vrcx vrcx-selinux`、削除するには `sudo dnf remove vrcx vrcx-selinux` を実行します。

## 起動

アプリ一覧から **VRCX** を起動するか、端末で `vrcx` を実行し、VRChat アカウントでログインします。Wayland セッションではネイティブ Wayland で起動します。

サンドボックスで許可するファイルは、VRCX のデータと所定の VRChat 関連パスに限られます。独自のフォルダーを使う場合は、そのパスに限ったローカルポリシーが必要です。Landguard の設定は、VRCX と一緒にインストールされる `vrcx-landguard` パッケージの `/etc/landguard/rules.d/app.vrcx.yaml` にあります。AppArmor の追加ルールは `/etc/apparmor.d/local/opt.VRCX.VRCX` に配置できます。
