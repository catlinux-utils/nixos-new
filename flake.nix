{
  description = "Multi-host NixOS flake (desktop, desktop-lite, laptop, server, wsl, installer ISO) with Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager/trunk";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # BlueVein: Bluetooth key-sync for dual-boot (not in nixpkgs; ships its own flake)
    bluevein = {
      url = "github:meowrch/BlueVein";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # per-host hardware quirks via specialArgs inputs (tracks master)
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Secure Boot: deliberately NOT following nixpkgs (lzbt absent from 26.11; UEFI only)
    lanzaboote.url = "github:nix-community/lanzaboote/v1.2.0";
  };

  outputs =
    # inputs@ binds all inputs for specialArgs.inputs
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      lib = nixpkgs.lib;
      unstable-overlay = import ./overlays/unstable.nix nixpkgs-unstable;
      mkHost = import ./lib/mkHost.nix {
        inherit
          lib
          self
          home-manager
          inputs
          unstable-overlay
          ;
      };
    in
    {
      nixosConfigurations = {
        desktop = mkHost { hostname = "desktop"; };

        # desktop-lite: desktop plus override module dropping heavy features
        desktop-lite = mkHost {
          hostname = "desktop";
          extraModules = [ ./hosts/desktop-lite.nix ];
        };

        laptop = mkHost { hostname = "laptop"; };
        server = mkHost { hostname = "server"; };
        wsl = mkHost { hostname = "wsl"; };

        # installer ISO: mkHost host built as image (see hosts/installer)
        installer = mkHost { hostname = "installer"; };
      };

      overlays.default = unstable-overlay;

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      devShells.${system}.default = nixpkgs.legacyPackages.${system}.mkShell {
        packages = with nixpkgs.legacyPackages.${system}; [
          nixfmt-tree
          nil
        ];
      };
    };
}
