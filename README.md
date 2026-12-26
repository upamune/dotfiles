# dotfiles

[![CI](https://github.com/upamune/dotfiles/actions/workflows/check.yml/badge.svg?branch=main)](https://github.com/upamune/dotfiles/actions/workflows/check.yml)

Apple Silicon の Mac と x86_64 Linux で使う開発環境。共通の CLI、ランタイム、設定は Nix で管理し、プロジェクトごとのバージョン指定には mise を使う。

| 環境 | 管理範囲 | 設定 |
| --- | --- | --- |
| macOS arm64 | nix-darwin と Home Manager | [hosts/macos.nix](hosts/macos.nix) |
| Linux amd64 | 既存のディストリビューション上の Home Manager | [hosts/linux.nix](hosts/linux.nix) |

## セットアップ

Git と [Nix](https://nixos.org/download/) を用意し、`nix-command` と `flakes` を有効にする。ログイン名が `upamune` 以外なら、[flake.nix](flake.nix) の `username` と [Git のユーザー設定](home/git.nix) を変更する。

```sh
git clone https://github.com/upamune/dotfiles.git
cd dotfiles
git config --local core.hooksPath .githooks
nix flake check --no-update-lock-file
```

検証が通ったら `nix run .#switch` で適用し、新しい端末を開く。Mac は適用時に sudo を使う。Linux では一般ユーザーのまま実行し、必要に応じて `~/.nix-profile/bin/zsh -l` で起動する。

<details>
<summary>初回の退避と旧環境からの移行</summary>

- Home Manager は内容が異なる既存の通常ファイルを `*.before-dotfiles` に退避する。退避先が既にある場合や、管理外のシンボリックリンクと衝突した場合は、該当ファイルを確認してから再実行する。
- Nix が `~/.config/mise/config.toml` を管理する。旧グローバル設定は自動移行しない。
- 対話用のローカル設定は `~/.config/zsh/local.zsh` に置く。旧 `~/.zshrc.local` は読み込まない。署名鍵や認証ヘルパーは端末側の `~/.gitconfig` で設定する。
- zsh の履歴は `~/.local/state/zsh/history` に保存する。旧履歴を読み込むには対話 zsh で `fc -R ~/zsh_history` を実行する。
- Mac の Colima は VZ と QEMU に対応。krunkit は無効で、既存 VM は自動移行しない。

</details>

## 設定を変える

| 変更したいもの | 編集先 |
| --- | --- |
| 共通 CLI、direnv、Neovim、eza | [home/cli.nix](home/cli.nix) |
| Git、delta、`gr` | [home/git.nix](home/git.nix) |
| Node、Go、Bun、Python、mise | [home/mise.nix](home/mise.nix) |
| zsh の起動、補完、履歴 | [home/zsh.nix](home/zsh.nix) |
| Ctrl-G でリポジトリ検索、Ctrl-R で履歴検索 | [home/search.nix](home/search.nix) |
| プロンプト | [home/starship.nix](home/starship.nix) |

CLI を追加するだけなら `home.packages` に 1 行足す。設定も必要なら `home/<ツール名>.nix` にまとめ、[home/default.nix](home/default.nix) から読み込む。新規ファイルは `git add` してから検証する。

```sh
nix fmt
nix flake check --no-update-lock-file
nix run .#switch
```

### プロジェクトごとのバージョン

プロジェクト内で `mise use node@24` のように指定する。既存の `mise.toml` は内容を確認してから `mise trust`、`mise install` を実行する。自動インストールは無効。

### エージェントからの実行

標準入出力が TTY の対話 zsh で、CI やエージェントの環境変数がない場合だけ、補完・エイリアス・プロンプト・mise のフックを読み込む。非対話時は Git や gh の入力待ちを抑え、必要なランタイムは `mise exec -- node --version` のように明示する。独自のエージェントには `AI_AGENT=1` を渡す。

## 更新と復旧

[Renovate](.github/renovate.json) が毎週月曜の朝に `flake.lock` の更新を確認する。GitHub Actions は SHA で固定し、更新を別の PR にまとめる。[CI](.github/workflows/check.yml) で両 OS のビルド、[zsh の動作](checks/shell.py)、静的検査、秘密情報の検査を確認してから手動でマージする。

| 操作 | コマンド |
| --- | --- |
| 取り込んで適用 | `git pull --ff-only` → `nix run .#switch` |
| 手動で入力を更新 | `nix flake update` または `nix flake update nixpkgs` |
| Mac で前の世代に戻す | `sudo darwin-rebuild --rollback` |
| Linux で以前の世代に戻す | `home-manager generations` で選んだ世代の `activate` を実行 |

参考にした記事は [dotfiles を AI agent のために作り変えた](https://tellme.tokyo/post/2026/10/01/ai-agent-first-dotfiles/) と [dotfiles の管理を Nix にしてよかった](https://tellme.tokyo/post/2026/10/17/nix-dotfiles-dependencies/)。
