# dotfiles

公開リポジトリ。秘密情報や端末固有の設定は Git と Nix store の外で扱う。
変更箇所の早見表と初回適用時の注意は [README.md](README.md) を参照。

- 対象は `aarch64-darwin` と `x86_64-linux`。ホスト環境を読み取らず、両方を純粋評価できる状態に保つ。
- ツール固有の設定とエイリアスは同じ Home Manager モジュールに置く。共有 CLI は Nix、プロジェクト専用のバージョン指定はプロジェクト側の mise で管理する。
- zsh の対話設定は `programs.zsh.initContent` に追加し、先頭の判定を維持する。判定やフックを変えたら `checks/shell.py` も確認する。
- 新規ファイルを Git に追加してから `nix fmt`、`nix flake check --no-update-lock-file`、`nix flake check --all-systems --no-build --no-update-lock-file` を実行する。他 OS の実ビルドは CI で確認する。
- 入力更新は `nix flake update [入力名]`。差分を確認し、状態バージョンは移行が必要な場合だけ変更する。
- コメントとコミットメッセージは日本語。実機への適用、push、マージは依頼された範囲で行う。
