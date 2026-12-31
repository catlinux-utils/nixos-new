{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config =
    lib.mkIf (osConfig.cfg.desktop.hyprland.enable && osConfig.cfg.networking.networkManager.enable)
      {
        # icons exported by name: package must also be in system profile
        services.network-manager-applet.enable = true;

        home.packages = [ pkgs.pavucontrol ];
      };
}
