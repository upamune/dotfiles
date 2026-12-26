---
name: nix-update
description: flake.lock を更新するとき、または Renovate の更新 PR を検証するときに使う。
---

[AGENTS.md](../../../AGENTS.md) に従って検証する。
手元での更新は `nix flake update`、特定の入力なら `nix flake update nixpkgs` のように絞る。
Renovate の PR を検証するときは提案されたロックをそのまま使う。
`git diff` で入力元、リビジョン、ハッシュ、入力の増減を確認する。
警告やビルド失敗を調べ、修正後に両 OS の検証結果と実機への適用有無を報告する。
