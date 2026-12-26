{
  programs.starship = {
    enable = true;
    settings = {
      format = "$directory$hostname$nix_shell$git_branch$git_commit$git_state$git_status $cmd_duration$line_break$character";
      right_format = "$golang$nodejs$aws$direnv";
      character = {
        success_symbol = "[YUKI.N>](bold green)";
        error_symbol = "[YUKI.N>](bold red)";
        vimcmd_symbol = "[YUKI.N>](bold purple)";
      };
      git_branch.format = " → [$branch]($style) ";
      hostname.ssh_only = true;
      nix_shell.format = "[󱄅]($style) ";
    };
  };
}
