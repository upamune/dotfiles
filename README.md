# dotfiles

Apple Silicon の Mac と x86_64 Linux 用。普段使う CLI と設定を `flake.lock` でまとめて固定する。プロジェクトごとに異なるランタイムは、そのリポジトリの `mise.toml` に任せる。

| 対象 | 管理する範囲 | flake 出力 |
| --- | --- | --- |
| macOS arm64 | nix-darwin で Finder、Dock、Caps Lock と Home Manager を管理 | `darwinConfigurations.mac` |
| Linux amd64 | Home Manager でユーザー環境を管理。既存のディストリビューションを利用 | `homeConfigurations.linux` |

## 最初に

Git と [Nix](https://nixos.org/download/) を用意し、`nix-command` と `flakes` を有効にする。Mac の Nix デーモンはインストーラー側で管理する。ユーザー名は両 OS とも `upamune`。別名で使う場合は [flake.nix](flake.nix) の `username` と [Git の署名者情報](home/git.nix) を先に確認する。

```sh
git clone https://github.com/upamune/dotfiles.git
cd dotfiles
git config --local core.hooksPath .githooks
nix flake check --no-update-lock-file
```

ここまではビルドと検査だけ。適用するときはリポジトリのルートで次を実行する。

```sh
nix run .#switch
```

Mac では適用時に sudo が必要。Linux は一般ユーザーのまま実行する。新しい端末を開く。Linux で既定のシェルが別にある場合は `~/.nix-profile/bin/zsh -l` で試せる。

### 初回に変わるもの

- Home Manager は内容の異なる既存の通常ファイルを同じ場所の `*.before-dotfiles` に退避する。同名の退避先や管理外のシンボリックリンクがあるときは、衝突を解消してから再実行する。
- `~/.config/mise/config.toml` は Nix が管理する。旧グローバルツールの一覧は自動移行しない。既にインストールされたランタイムや VM は削除しない。
- `~/.zshrc.local` は読み込まない。必要な対話設定だけ `~/.config/zsh/local.zsh` に移す。署名鍵・認証ヘルパーは `~/.gitconfig` など端末側で管理する。秘密情報は公開リポジトリや Nix store に入れない。
- Mac の Colima では VZ または QEMU を使う。krunkit は無効。旧バージョンの VM の起動や移行は行わない。

## 変更する

| 変えたいもの | 編集先 |
| --- | --- |
| 共通 CLI、Mac 専用 CLI | [home/cli.nix](home/cli.nix) の `home.packages` |
| Git、delta、`gr` | [home/git.nix](home/git.nix) |
| Node、Go、Bun、Python の既定版と mise | [home/mise.nix](home/mise.nix) |
| zsh の判定・補完・履歴 | [home/zsh.nix](home/zsh.nix) |
| Ctrl-G の ghq 検索、Ctrl-R の Atuin | [home/search.nix](home/search.nix) |
| Starship | [home/prompt.nix](home/prompt.nix) |
| OS 固有の設定 | [hosts/macos.nix](hosts/macos.nix)、[hosts/linux.nix](hosts/linux.nix) |

設定を伴うツールは `home/<名前>.nix` にインストール、設定、キーバインドをまとめ、[home/default.nix](home/default.nix) の `imports` に足す。別のツールを内部から呼ぶときは `lib.getExe pkgs.fzf` のように実行ファイルを参照する。新規ファイルは `git add` してから評価する。

```sh
nix fmt
nix flake check --no-update-lock-file
nix run .#switch
```

**プロジェクト専用のツール** はプロジェクトのルートで `mise use node@24` などを実行する。既存の設定は内容を確認してから `mise trust`、`mise install` で導入する。自動インストールは無効。非対話シェルからプロジェクトのバージョンを使う場合は `mise exec -- node --version` のように明示する。

## シェルの動作

標準入出力が TTY の対話 zsh で、CI やエージェントの環境変数がないときだけ補完、プロンプト、エイリアスや mise のフックを読み込む。標準コマンドの名前は両モードで維持する。エージェント側はページャを `cat`、エディタを `false` にし、Git と gh の対話プロンプトを抑える。独自のエージェントでは `AI_AGENT=1` を渡す。この判定はアクセス制御には使えない。

[シェルのテスト](checks/shell.py) は生成済みの起動ファイルを一時 HOME で実行する。設計の参考にした記事は [dotfiles を AI agent のために作り変えた](https://tellme.tokyo/post/2026/10/01/ai-agent-first-dotfiles/) と [dotfiles の管理を Nix にしてよかった](https://tellme.tokyo/post/2026/10/17/nix-dotfiles-dependencies/)。

## 更新と復旧

[Renovate](.github/renovate.json) が毎週月曜の 0〜7 時（日本時間）に `flake.lock` の更新を試みる。GitHub Actions はコミット SHA を固定し、リリース後 3 日を目安にまとめて更新する。更新は PR まで。差分と [CI](.github/workflows/check.yml) を確認して手動でマージし、各端末で取り込んでから適用する。

- 手元で更新するには `nix flake update`。個別なら `nix flake update nixpkgs`。更新後は `git diff -- flake.lock` と `nix flake check --no-update-lock-file` で確認する。
- CI は PR と main への push で両 OS の構成をビルドし、zsh と静的検査を実行する。Linux では `nix run .#gitleaks -- git --redact --log-opts=--all .` で全履歴を検査する。Actions の設定は actionlint と zizmor で検査する。実機への適用は行わない。
- Mac は `sudo darwin-rebuild --rollback`、Linux は `home-manager generations` で選んだ以前の世代の `/nix/store/…-home-manager-generation/activate` を実行する。世代を戻しても管理外ファイルやアプリのデータは元に戻らない。
