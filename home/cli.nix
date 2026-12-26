{ lib, pkgs, ... }:
{
  home.packages =
    with pkgs;
    [
      # 検索とデータ変換
      ast-grep
      bat
      fd
      jq
      ripgrep
      yq-go

      # 開発ツール
      gitleaks
      gnumake
      hyperfine
      shellcheck
      shfmt
      uv

      # エージェント
      claude-code
      codex

      # コンテナと認証
      _1password-cli
      awscli2
      docker-client
      docker-compose
      lazydocker
      nerd-fonts.fira-code
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      # VZ / QEMU を使う。krunkit の gfxstream は Darwin でビルドできない。
      (colima.override { krunkit.meta.platforms = [ ]; })
      # BSD 版の ls / stat / sed などをそのまま使う。
      (runCommand "timeout" { } ''
        mkdir -p "$out/bin"
        ln -s ${coreutils}/bin/timeout "$out/bin/timeout"
      '')
    ];

  programs = {
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    neovim = {
      enable = true;
      withPython3 = false;
      withRuby = false;
    };
    eza = {
      enable = true;
      enableZshIntegration = false;
    };
    zsh.shellAliases = {
      l = "${lib.getExe pkgs.eza} --icons";
      ll = "${lib.getExe pkgs.eza} -l --icons";
      la = "${lib.getExe pkgs.eza} -a --icons";
    };
  };
}
