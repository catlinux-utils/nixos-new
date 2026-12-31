{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkIf (osConfig.cfg.bluetooth.enable && osConfig.cfg.desktop.enable) {
    services.blueman-applet.enable = true;

    home.packages = [ pkgs.blueman ];
  };
}
