{
  lib,
  cfg,
  pkgs,
  ...
}:
{
  config = lib.mkIf cfg.desktop.hyprland.enable {
    home.packages = [ pkgs.hyprshot ];
  };
}
