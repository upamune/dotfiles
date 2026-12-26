{ username, ... }:
{
  imports = [ ../home ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  targets.genericLinux.enable = true;
  programs.home-manager.enable = true;
  fonts.fontconfig.enable = true;
}
