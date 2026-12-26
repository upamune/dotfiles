{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    gh
    git-wt
    jujutsu
    lazygit
    tig
  ];

  programs.git = {
    enable = true;
    settings = {
      user.name = "Yu SERIZAWA(@upamune)";
      user.email = "info@serizawa.me";
      github.user = "upamune";
      init.defaultBranch = "main";
      push.default = "simple";
      fetch.prune = true;
      alias.root = "rev-parse --show-toplevel";
      core.pager = lib.getExe pkgs.delta;
      interactive.diffFilter = "${lib.getExe pkgs.delta} --color-only";
    };
  };
  programs.zsh = {
    shellAliases = {
      gs = "git status";
      gc = "git commit";
      gpush = "git push origin HEAD";
      gpull = "git pull";
    };
    initContent = ''
      gr() {
        local root
        root=$(${lib.getExe pkgs.git} rev-parse --show-toplevel) || return
        builtin cd -- "$root"
      }
    '';
  };
}
