{ pkgs, username, ... }:
{
  # Nix 自体の更新とサービス管理はインストーラー側に任せる。
  nix.enable = false;

  users.users.${username}.home = "/Users/${username}";
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-dotfiles";
    users.${username} = {
      imports = [ ../home ];
      home.packages = with pkgs; [
        # VZ / QEMU を使う。krunkit の gfxstream は Darwin でビルドできない。
        (colima.override { krunkit.meta.platforms = [ ]; })
        # BSD 版の ls / stat / sed などをそのまま使う。
        (runCommand "timeout" { } ''
          mkdir -p "$out/bin"
          ln -s ${coreutils}/bin/timeout "$out/bin/timeout"
        '')
      ];
    };
  };

  environment.shells = [ pkgs.zsh ];
  programs.zsh = {
    enableBashCompletion = false;
    enableGlobalCompInit = false;
    promptInit = "";
  };

  system = {
    primaryUser = username;
    stateVersion = 4;
    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToEscape = true;
    };
    defaults = {
      finder = {
        AppleShowAllExtensions = true;
        AppleShowAllFiles = true;
        CreateDesktop = false;
        FXEnableExtensionChangeWarning = false;
        ShowPathbar = true;
        ShowStatusBar = true;
      };
      dock = {
        autohide = true;
        show-recents = false;
        orientation = "left";
        mineffect = "scale";
      };
    };
  };
}
