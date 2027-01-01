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
    storage.btrfs.enable = true;

    # identity: script-parsed (nixos-copy-repo); rest falls back to defaults
    user = {
      name = "cat";
      fullName = "cat";
    };
    repo.remote = "git@github.com:catlinux-utils/nixos-new.git";

    # wallpaper seeds theming state exactly once; never re-applied
    home.theming.enable = true;
    home.theming.wallpapers = [
      ../../wallpapers/dusk.png
      ../../wallpapers/dawn.png
      ../../wallpapers/moss.png
      ../../wallpapers/ember.png
    ];
    home.theming.wallpaper = ../../wallpapers/dusk.png;

    boot.enable = true;
    boot.zenKernel.enable = true;
    boot.plymouth.enable = true;
    boot.secureBoot.enable = true;
    boot.secureBoot.autoKeys.enable = true;
    boot.memtest.enable = true;
    networking.networkManager.enable = true;
    networking.resolved.enable = true;
    audio.enable = true;
    graphics.enable = true;
    ssh.enable = true;
    gaming.enable = true;
    desktop.hyprland.enable = true;
    compat.nix-ld.enable = true;
    compat.envfs.enable = true;
    compat.appimage.enable = true;
    ollama.enable = true;
    #ollama.rocmGfx = "10.3.0";
    kdeconnect.enable = true;

    home.direnv.enable = true;

    firmware.enable = true;
    storage.enable = true;
    bluetooth.enable = true;
  };

  # first-install marker — do NOT bump together with the nixpkgs pin
  system.stateVersion = "26.05";
}
