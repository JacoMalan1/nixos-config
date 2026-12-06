{
  description = "System Configuration flake";

  inputs = {
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs-stable";
      inputs.rust-overlay.follows = "rust-overlay";
    };
    strain = {
      url = "github:JacoMalan1/strain/0.1.4";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    netextender = {
      url = "github:JacoMalan1/nixos-netextender";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell/v5.5.0";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    tree-sitter-melt = {
      url = "gitlab:CodeLog-Development/tree-sitter-melt";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs-stable,
      nixpkgs-unstable,
      home-manager,
      lanzaboote,
      agenix,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      channels = default: final: prev: {
        stable =
          if default == "stable" then
            final
          else
            import nixpkgs-stable {
              inherit system;
              config = { inherit (prev.config) allowUnfree permittedInsecurePackages; };
            };
        unstable =
          if default == "unstable" then
            final
          else
            import nixpkgs-unstable {
              inherit system;
              config = { inherit (prev.config) allowUnfree permittedInsecurePackages; };
            };
      };
      localPackages = final: prev: {
        dotnet-combined = final.callPackage ./pkgs/dotnet-combined.nix { };
      };
    in
    {
      nixosConfigurations = {
        hotbox = nixpkgs-stable.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit system;
          };
          modules = [
            lanzaboote.nixosModules.lanzaboote
            ./hosts/hotbox
            {
              nixpkgs.overlays = [
                (channels "stable")
                localPackages
              ];
            }
            agenix.nixosModules.default
          ];
        };
        django = nixpkgs-stable.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit system;
          };
          modules = [
            lanzaboote.nixosModules.lanzaboote
            ./hosts/django
            {
              nixpkgs.overlays = [
                (channels "stable")
                localPackages
              ];
            }
            agenix.nixosModules.default
          ];
        };
        nixos-wsl = nixpkgs-unstable.lib.nixosSystem {
          # WSL Configuration
          inherit system;
          specialArgs = {
            inherit inputs;
            inherit system;
          };

          modules = [
            inputs.nixos-wsl.nixosModules.default
            inputs.home-manager.nixosModules.home-manager
            ./hosts/nixos-wsl
            { nixpkgs.overlays = [ (channels "unstable") ]; }
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = {
                inherit inputs;
                inherit system;
              };
              home-manager.users.jacom = { ... }: {
                imports = [
                  inputs.nixvim.homeModules.nixvim
                  ./home/jacom/nixos-wsl.nix
                ];
              };
            }
          ];
        };
      };

      formatter.${system} = nixpkgs-unstable.legacyPackages.${system}.nixfmt-tree;

      homeConfigurations = {
        "jacom@hotbox" = home-manager.lib.homeManagerConfiguration {
          extraSpecialArgs = {
            inherit inputs;
            inherit system;
          };
          pkgs = import inputs.nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
            overlays = [ (channels "unstable") ];
          };
          modules = [
            ./home/jacom/hotbox.nix
            inputs.nixvim.homeModules.nixvim
            inputs.noctalia.homeModules.default
            agenix.homeManagerModules.default
          ];
        };
        "jacom@django" = home-manager.lib.homeManagerConfiguration {
          extraSpecialArgs = {
            inherit inputs;
            inherit system;
          };
          pkgs = import inputs.nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
            overlays = [ (channels "unstable") ];
          };
          modules = [
            ./home/jacom/django.nix
            inputs.nixvim.homeModules.nixvim
            agenix.homeManagerModules.default
            inputs.noctalia.homeModules.default
          ];
        };
      };
    };
}
