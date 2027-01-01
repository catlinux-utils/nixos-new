{
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.common-gpu-amd
    inputs.nixos-hardware.nixosModules.common-cpu-amd
    inputs.nixos-hardware.nixosModules.gigabyte-b650
  ];

  cfg = {
    boot = {
      enable = true;
      zenKernel.enable = true;
      plymouth.enable = true;
      secureBoot = {
        enable = true;
        autoKeys.enable = true;
      };
      #memtest.enable = true;
    };

    networking = {
      networkManager.enable = true;
      resolved.enable = true;
    };

    audio.enable = true;
    graphics.enable = true;
    ssh.enable = true;
    gaming.enable = true;
    desktop.hyprland.enable = true;

    storage = {
      enable = true;
      btrfsMaintenance.enable = true;
    };

    compat = {
      nix-ld.enable = true;
      envfs.enable = true;
      appimage.enable = true;
    };

    ollama.enable = true;
    #ollama.rocmGfx = "10.3.0";
    kdeconnect.enable = true;

    firmware.enable = true;
    bluetooth.enable = true;

    sandbox.flatpak.enable = true;
    virtualisation.libvirt.enable = true;

    home = {
      theming = {
        # wallpaper seeds theming state exactly once; never re-applied
        enable = true;
        wallpapers = [
          ../../wallpapers/dusk.png
          ../../wallpapers/dawn.png
          ../../wallpapers/moss.png
          ../../wallpapers/ember.png
        ];
        wallpaper = ../../wallpapers/dusk.png;
      };
      direnv.enable = true;
    };
  };

  # first-install marker — do NOT bump together with the nixpkgs pin
  system.stateVersion = "26.05";
}
