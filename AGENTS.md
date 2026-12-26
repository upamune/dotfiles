# dotfiles

[README](README.md) に設定の編集先と適用手順がある。公開リポジトリなので秘密情報と端末固有の設定は Git と Nix store の外で扱う。

- 両 OS で純粋評価を保つ。ツール固有の設定とエイリアスは同じモジュールに置き、内部で呼ぶコマンドには `lib.getExe` を使う。
- 対話用の処理は `programs.zsh.initContent` の先頭の判定より後に置く。起動条件を変えた場合は [checks/shell.py](checks/shell.py) も更新する。
- Renovate の PR は提案されたロックのまま検証する。入力元・リビジョン・ハッシュと入力の増減を確認し、状態バージョンは移行時だけ変更する。
- コメントとコミットメッセージは日本語。実機への適用、push、マージは依頼の範囲で行う。

新規ファイルを Git に追加したら以下を実行する。実ビルドは手元の OS と両 OS の CI で確認する。

```sh
nix fmt
nix flake check --no-update-lock-file
nix flake check --all-systems --no-build --no-update-lock-file
```
