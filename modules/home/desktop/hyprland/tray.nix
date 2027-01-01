{
  lib,
  cfg,
  pkgs,
  ...
}:
{
  config = lib.mkIf (cfg.desktop.hyprland.enable && cfg.networking.networkManager.enable) {
    # icons exported by name: package must also be in system profile
    services.network-manager-applet.enable = true;

    home.packages = [ pkgs.pavucontrol ];
  };
}
