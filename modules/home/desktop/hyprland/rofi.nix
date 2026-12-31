{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  # HM rofi module would generate config.rasi, conflicting with vendored file
  config = lib.mkIf osConfig.cfg.desktop.hyprland.enable {
    home.packages = [ pkgs.rofi ];
    xdg.configFile."rofi/config.rasi".source = ./rofi.rasi;
  };
}
