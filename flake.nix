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
      policy.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "1password-cli"
          "claude-code"
        ];

      darwin = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit username; };
        modules = [
          home-manager.darwinModules.home-manager
          ./hosts/macos.nix
          {
            nixpkgs.hostPlatform = mac;
            nixpkgs.config = policy;
          }
        ];
      };

      linuxHome = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = linux;
          config = policy;
        };
        extraSpecialArgs = { inherit username; };
        modules = [ ./hosts/linux.nix ];
      };

      darwinRebuild = nix-darwin.packages.${mac}.darwin-rebuild;
      homeManager = home-manager.packages.${linux}.home-manager;
      targets = {
        ${mac} = {
          generation = darwin.system;
          home = darwin.config.home-manager.users.${username}.home;
          command = "${darwinRebuild}/bin/darwin-rebuild switch --sudo --flake ${self}#mac";
        };
        ${linux} = {
          generation = linuxHome.activationPackage;
          home = linuxHome.config.home;
          command = "${homeManager}/bin/home-manager switch -b before-dotfiles --flake ${self}#linux";
        };
      };

      eachSystem = f: lib.mapAttrs (system: target: f nixpkgs.legacyPackages.${system} target) targets;
    in
    {
      darwinConfigurations.mac = darwin;
      homeConfigurations.linux = linuxHome;

      packages = eachSystem (
        pkgs: target:
        let
          expectedHome = lib.escapeShellArg target.home.homeDirectory;
        in
        {
          default = target.generation;
          inherit (pkgs) gitleaks;
          switch = pkgs.writeShellApplication {
            name = "switch";
            text = ''
              if (( $# )); then
                echo 'Usage: nix run .#switch' >&2
                exit 2
              fi
              if [[ $(id -un) != ${lib.escapeShellArg username} || "$HOME" != ${expectedHome} ]]; then
                echo '適用先のユーザー名とホームを確認してください。' >&2
                exit 1
              fi
              exec ${target.command} --no-update-lock-file
            '';
          };
        }
      );
      formatter = eachSystem (pkgs: _: pkgs.nixfmt-tree);
      checks = eachSystem (
        pkgs: target:
        import ./checks {
          inherit pkgs;
          src = self;
          packages = self.packages.${pkgs.stdenv.hostPlatform.system};
          home = target.home.activationPackage;
        }
      );
    };
}
