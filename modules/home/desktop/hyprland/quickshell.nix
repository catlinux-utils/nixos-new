{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.desktop.hyprland.enable {
    home.packages = [ pkgs.playerctl ];

    programs.quickshell = {
      enable = true;
      configs.default = ./quickshell;
      activeConfig = "default";
      systemd.enable = true;
    };
  };
}
