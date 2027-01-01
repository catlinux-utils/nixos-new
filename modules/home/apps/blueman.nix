{
  lib,
  cfg,
  pkgs,
  ...
}:
{
  config = lib.mkIf (cfg.bluetooth.enable && cfg.desktop.enable) {
    services.blueman-applet.enable = true;

    home.packages = [ pkgs.blueman ];
  };
}
