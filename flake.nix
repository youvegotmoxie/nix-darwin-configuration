{
  description = "Darwin system flake";

  inputs = {
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
    nil = {
      url = "github:oxalica/nil";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    strace-macos = {
      url = "github:Mic92/strace-macos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    nix-darwin,
    home-manager,
    nixpkgs,
    sops-nix,
    nix-index-database,
    rex,
    ...
  }: let
    mkDarwinHost = {
      mainUser,
      hostDir,
      system ? "aarch64-darwin",
    }:
      nix-darwin.lib.darwinSystem {
        inherit system;
        modules = [
          ./hosts/${hostDir}/darwin.nix
          ./hosts/shared/software/options.nix
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              users.${mainUser} = {
                imports = [
                  sops-nix.homeManagerModules.sops
                  ./hosts/shared/software/sops.nix
                  ./hosts/${hostDir}/users/${mainUser}/home-manager/home.nix
                  nix-index-database.homeModules.default
                ];
              };
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hmback";
              extraSpecialArgs = {
                flake-inputs = inputs;
                inherit inputs system;
              };
            };
          }
        ];
        specialArgs = {
          inherit inputs mainUser system;
        };
      };
    mkNixOSHost = {
      mainUser,
      hostDir,
      system ? "x86_64-linux",
    }:
      nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./hosts/${hostDir}/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              users.${mainUser} = {
                imports = [
                  rex.homeManagerModules.default
                  nix-index-database.homeModules.default
                  ./hosts/${hostDir}/users/${mainUser}/home-manager/home.nix
                ];
              };
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hmback";
              extraSpecialArgs = {
                flake-inputs = inputs;
                inherit inputs system;
              };
            };
          }
        ];
        specialArgs = {
          inherit inputs mainUser system hostDir;
        };
      };
  in {
    darwinConfigurations = {
      "MBEASLEY-26MBP" = mkDarwinHost {
        mainUser = "mbeasley";
        hostDir = "MBEASLEY-26MBP";
      };
      "mike-macbook-pro" = mkDarwinHost {
        mainUser = "mike";
        hostDir = "mike-macbook-pro";
      };
      "mike-mac-mini" = mkDarwinHost {
        mainUser = "mike";
        hostDir = "mike-mac-mini";
      };
    };
    nixosConfigurations = {
      "fw-desktop" = mkNixOSHost {
        mainUser = "mike";
        hostDir = "fw-desktop";
      };
      "llama-server" = mkNixOSHost {
        mainUser = "mike";
        hostDir = "llama-server";
      };
    };
  };
}
