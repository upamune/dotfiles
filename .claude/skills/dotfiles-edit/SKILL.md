---
name: dotfiles-edit
description: このリポジトリに CLI、zsh、Git、macOS などの設定を追加・変更するときに使う。
---

[AGENTS.md](../../../AGENTS.md) と [README の変更箇所一覧](../../../README.md#変更する) を確認する。
単独の CLI は `home/cli.nix` に加える。設定を伴う場合は `home/` にモジュールを作り `home/default.nix` から import する。
既存のモジュールを外したとき、別のモジュールが PATH 依存で壊れないか確認する。
検証と実機への適用を分ける。ビルドだけなら `nix build --no-link` を使う。
