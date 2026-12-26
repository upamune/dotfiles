{
  imports = [
    ./cli.nix
    ./git.nix
    ./mise.nix
    ./prompt.nix
    ./search.nix
    ./zsh.nix
  ];

  home.stateVersion = "25.05";
  xdg.enable = true;
}
