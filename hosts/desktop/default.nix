{
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    # AMD GPU stack (initrd amdgpu, 32-bit GL) + Ryzen 7000 microcode
    # + B650 suspend fix (immediate-wakeup bug)
    inputs.nixos-hardware.nixosModules.common-gpu-amd
    inputs.nixos-hardware.nixosModules.common-cpu-amd
    inputs.nixos-hardware.nixosModules.gigabyte-b650
  ];

  cfg = {
    storage.btrfs.enable = true;

    # identity — script-parsed (scripts/nixos-copy-repo); fullName/locale/git
    # commit identity fall back to the core option defaults + hosts/common.nix
    user = {
      name = "cat";
      fullName = "ThePolishcat";
    };
    repo.remote = "git@github.com:catlinux-utils/nixos-new.git";

    # matugen palette from the running wallpaper + waypaper picker
    # (SUPER+SHIFT+W); `wallpaper` is the install-time default — seeds
    # ~/.local/state/theming/current exactly once, never re-applied after
    home.theming.enable = true;
    home.theming.wallpapers = [
      ../../wallpapers/dusk.png
      ../../wallpapers/dawn.png
      ../../wallpapers/moss.png
      ../../wallpapers/ember.png
    ];
    home.theming.wallpaper = ../../wallpapers/dusk.png;

    # features — host matrix: PLAN.md §1.7
    boot.enable = true;
    boot.zenKernel.enable = true;
    boot.plymouth.enable = true;
    boot.secureBoot.enable = true; # UKIs via lanzaboote; ESP at /efi
    boot.secureBoot.autoKeys.enable = true;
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
    ollama.rocmGfx = "10.3.0";
    kdeconnect.enable = true;

    # standard defaults — PLAN.md §2.1
    firmware.enable = true;
    storage.enable = true;
    bluetooth.enable = true;
    printing.enable = true;
    geolocation.enable = true;
    tailscale.enable = true;
  };

  # first-install marker — do NOT bump together with the nixpkgs pin
  system.stateVersion = "26.05";
}
