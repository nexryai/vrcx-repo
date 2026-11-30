# VRCX の Linux パッケージ

VRChat のフレンド管理ツール VRCX の公式安定版を、64 ビット Intel・AMD (x86_64) の Linux にインストールできます。Debian・Ubuntu では APT、Fedora では DNF を使います。

## Debian・Ubuntu (APT)

次のコマンドで公開鍵と配布リポジトリを登録し、VRCX をインストールします。Debian 12・13、Ubuntu 24.04 向けです。

```sh
curl -fLO https://nexryai.github.io/vrcx-repo/vrcx-archive-key.asc
sudo install -D -m 0644 vrcx-archive-key.asc /etc/apt/keyrings/vrcx-archive-key.asc
echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/vrcx-archive-key.asc] https://nexryai.github.io/vrcx-repo/apt stable main' \
  | sudo tee /etc/apt/sources.list.d/vrcx.list
sudo apt update
sudo apt install vrcx
```

更新するには `sudo apt update && sudo apt install --only-upgrade vrcx`、削除するには `sudo apt remove vrcx` を実行します。

## Fedora (DNF)

次のコマンドで配布リポジトリを登録し、VRCX をインストールします。DNF が署名鍵の取り込みを確認したら承認します。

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
sudo dnf install vrcx
```

更新するには `sudo dnf upgrade --refresh vrcx`、削除するには `sudo dnf remove vrcx` を実行します。

## 起動

アプリ一覧から **VRCX** を起動し、VRChat アカウントでログインします。
