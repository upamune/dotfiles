{ lib, pkgs, ... }:
{
  home.packages = [ pkgs.ghq ];
  programs = {
    atuin = {
      enable = true;
      settings = {
        auto_sync = false;
        update_check = false;
        secrets_filter = true;
      };
    };
    fzf = {
      enable = true;
      historyWidget.command = "";
      defaultOptions = [ "--bind=ctrl-n:down,ctrl-p:up" ];
    };
    zoxide.enable = true;
    zsh.initContent = ''
      # 選択したパスはコマンド文字列として再評価しない。
      select-ghq-repository() {
        local repo
        repo=$(${lib.getExe pkgs.ghq} list -p | ${lib.getExe pkgs.fzf} --cycle) || return 0
        builtin cd -- "$repo" && zle reset-prompt
      }
      zle -N select-ghq-repository
      bindkey '^G' select-ghq-repository
    '';
  };
}
