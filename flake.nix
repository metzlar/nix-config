{
  description = "Ivan's NixOS and macOS configurations";

  inputs = {
    # Linux follows the stable release.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # macOS follows unstable. Linux also takes a few fast-moving tools from it.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager-unstable = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      home-manager-unstable,
      nix-darwin,
      ...
    }:
    let
      # Home Manager settings that are the same on every machine.
      homeManagerFor = system: homeModule: {
        home-manager = {
          useGlobalPkgs = true;
          backupFileExtension = "backup";
          extraSpecialArgs.pkgs-unstable = import nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
          users.ivan = import homeModule;
        };
      };
    in
    {
      nixosConfigurations.ivan-nix = nixpkgs.lib.nixosSystem {
        modules = [
          ./hosts/ivan-nix/configuration.nix
          home-manager.nixosModules.home-manager
          (homeManagerFor "x86_64-linux" ./home/linux.nix)
        ];
      };

      darwinConfigurations.mbp = nix-darwin.lib.darwinSystem {
        modules = [
          ./hosts/mbp/configuration.nix
          home-manager-unstable.darwinModules.home-manager
          (homeManagerFor "aarch64-darwin" ./home/darwin.nix)
          {
            # Unstable's devenv and nixd do not compile against its current
            # libgit2 and Nix (December 2026). Remove this once they build again.
            nixpkgs.overlays = [
              (_: _: { inherit (nixpkgs.legacyPackages.aarch64-darwin) devenv nixd; })
            ];
          }
        ];
      };
    };
}
