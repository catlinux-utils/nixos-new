{
  lib,
  self,
  home-manager,
  inputs,
  unstable-overlay,
}:
{
  hostname,
  system ? "x86_64-linux",
  extraModules ? [ ],
}:

lib.nixosSystem {
  inherit system;
  # self: flake source, embedded by the installer ISO
  specialArgs = {
    inherit inputs self;
  };

  modules = [
    (
      { config, ... }:
      {
        options.cfg.repo.remote = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          # parsed by scripts/nixos-copy-repo (no flake eval)
          description = ''
            Origin URL for the flake working copy at cfg.nh.flakeDir.
            scripts/nixos-copy-repo reads it from the host file and
            preconfigures the delivered copy's git (origin + main tracking) —
            so later hardware-configuration changes can be committed (identity:
            cfg.home.git) and pushed from the host itself.
          '';
        };

        config = {
          networking.hostName = hostname;
          cfg.nh.flakeDir = lib.mkDefault "/home/${config.cfg.user.name}/github/nixos";

          # first-install marker — do NOT bump together with the nixpkgs pin
          system.stateVersion = "26.05";
        };
      }
    )
    { nixpkgs.overlays = [ unstable-overlay ]; }
    ../hosts/common.nix
    ../modules/nixos
    ../hosts/${hostname}

    home-manager.nixosModules.home-manager
    (
      { config, ... }:
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.extraSpecialArgs = {
          inherit inputs;
          # home modules read the host's cfg tree directly (cfg.*) instead of osConfig.cfg.*
          cfg = config.cfg;
        };
        # HM takes over files as .backup instead of failing activation
        home-manager.backupFileExtension = "backup";
        # username pinned to cfg.user.name so HM defaults never win
        home-manager.users.${config.cfg.user.name} = {
          imports = [ ../modules/home ];
          home.username = config.cfg.user.name;
          home.homeDirectory = "/home/${config.cfg.user.name}";
        };
        # first-install marker: do NOT bump with the nixpkgs pin
        home-manager.sharedModules = [ { home.stateVersion = "26.05"; } ];
      }
    )
  ]
  ++ extraModules;
}
