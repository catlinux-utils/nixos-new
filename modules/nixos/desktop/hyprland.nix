{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.desktop.hyprland.enable = lib.mkEnableOption "Hyprland";

  config = lib.mkIf config.cfg.desktop.hyprland.enable {
    cfg.desktop.enable = true;
    cfg.graphics.enable = lib.mkDefault true;
    cfg.audio.enable = lib.mkDefault true;

    programs.hyprland = {
      enable = true;
      withUWSM = true;
      package = pkgs.unstable.hyprland;
    };

    # do NOT set binPath to wrapper: uwsm aborts on live media -> login loop

    # without pin: autologin misses uwsm entry, session units never start
    services.displayManager.defaultSession = lib.mkDefault "hyprland-uwsm";

    security.polkit.enable = true;

    security.pam.services.hyprlock = { };

    services.displayManager.gdm.enable = lib.mkDefault true;

    # `login` keyring unlock
    services.gnome.gnome-keyring.enable = true;
    security.pam.services.login.enableGnomeKeyring = true;
    security.pam.services.gdm-autologin.enableGnomeKeyring = true;

    # tray icons resolved by name: keep packages in system profile
    environment.systemPackages = [
      pkgs.networkmanagerapplet
      pkgs.blueman
    ];
  };
}
