{
  description = "upamune's macOS and Linux environments";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
    }:
    let
      inherit (nixpkgs) lib;
      username = "upamune";
      mac = "aarch64-darwin";
      linux = "x86_64-linux";
      eachSystem = lib.genAttrs [
        mac
        linux
      ];
      policy.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "1password-cli"
          "claude-code"
        ];

      darwin = nix-darwin.lib.darwinSystem {
        modules = [
          home-manager.darwinModules.home-manager
          ./hosts/macos.nix
          {
            nixpkgs.hostPlatform = mac;
            nixpkgs.config = policy;
            system.primaryUser = username;
            users.users.${username}.home = "/Users/${username}";
            home-manager.users.${username} = ./home;
          }
        ];
      };
      linuxHome = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = linux;
          config = policy;
        };
        modules = [
          ./home
          ./hosts/linux.nix
          {
            home.username = username;
            home.homeDirectory = "/home/${username}";
          }
        ];
      };
      homes = {
        ${mac} = darwin.config.home-manager.users.${username};
        ${linux} = linuxHome.config;
      };
    in
    {
      darwinConfigurations.mac = darwin;
      homeConfigurations.linux = linuxHome;

      packages = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          isMac = system == mac;
          targetHome = homes.${system}.home.homeDirectory;
          darwinRebuild = nix-darwin.packages.${mac}.darwin-rebuild;
          homeManager = home-manager.packages.${linux}.home-manager;
          rebuild =
            if isMac then
              "${darwinRebuild}/bin/darwin-rebuild switch --sudo --flake ${self}#mac"
            else
              "${homeManager}/bin/home-manager switch -b before-dotfiles --flake ${self}#linux";
        in
        {
          default = if isMac then darwin.system else linuxHome.activationPackage;
          inherit (pkgs) gitleaks;
          switch = pkgs.writeShellApplication {
            name = "switch";
            text = ''
              if (( $# )); then
                echo 'Usage: nix run .#switch' >&2
                exit 2
              fi
              if [[ $(id -un) != ${lib.escapeShellArg username} || "$HOME" != ${lib.escapeShellArg targetHome} ]]; then
                echo '適用先のユーザー名とホームを flake.nix で確認してください。' >&2
                exit 1
              fi
              exec ${rebuild} --no-update-lock-file
            '';
          };
        }
      );
      formatter = eachSystem (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
      checks = eachSystem (
        system:
        (import ./checks {
          pkgs = nixpkgs.legacyPackages.${system};
          generation = homes.${system}.home.activationPackage;
          src = self;
        })
        // {
          inherit (self.packages.${system}) switch;
          generation = self.packages.${system}.default;
        }
      );
    };
}
