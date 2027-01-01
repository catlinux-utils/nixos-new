{
  imports = [
    ./hardware-configuration.nix
    # nixos-hardware quirks — replace with actual model
  ];

  cfg = {
    storage.btrfs = {
      enable = true;
      light = true;
    };

    # identity: script-parsed (nixos-copy-repo); rest falls back to defaults
    user = {
      name = "cat";
      fullName = "cat";
    };
    repo.remote = "git@github.com:catlinux-utils/nixos-new.git";

    # wallpaper seeds palette only; GNOME owns wallpaper, hyprpaper off
    home.theming.enable = true;
    home.theming.wallpapers = [
      ../../wallpapers/dusk.png
      ../../wallpapers/dawn.png
      ../../wallpapers/moss.png
      ../../wallpapers/ember.png
    ];
    home.theming.wallpaper = ../../wallpapers/dusk.png;

    boot.enable = true;
    boot.secureBoot.enable = true;
    boot.secureBoot.autoKeys.enable = true;
    networking.networkManager.enable = true;
    networking.resolved.enable = true;
    audio.enable = true;
    graphics.enable = true;
    ssh.enable = true;
    desktop.gnome.enable = true;
    compat.nix-ld.enable = true;
    compat.envfs.enable = true;
    compat.appimage.enable = true;
    kdeconnect.enable = true;

    firmware.enable = true;
    storage.enable = true;
    bluetooth.enable = true;
    printing.enable = true;
    geolocation.enable = true;
    tailscale.enable = true;
    syncthing.enable = true;

    # candidates when hardware known: ppd default collides with tlp/auto-cpufreq
  };

  # first-install marker — do NOT bump together with the nixpkgs pin
  system.stateVersion = "26.05";
}
