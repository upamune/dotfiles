{ pkgs, ... }:
{
  # ディレクトリを問わず使える既定のランタイム。
  home.packages = with pkgs; [
    bun
    go
    nodejs_24
    python3
  ];

  programs.mise = {
    enable = true;
    enableZshIntegration = true;
    globalConfig.settings = {
      auto_install = false;
      exec_auto_install = false;
      not_found_auto_install = false;
      task.run_auto_install = false;
    };
  };
}
