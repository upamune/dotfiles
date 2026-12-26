{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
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

    # 認証とクラウド
    _1password-cli
    awscli2

    # コンテナ
    docker-client
    docker-compose
    lazydocker

    # フォント
    nerd-fonts.fira-code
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
