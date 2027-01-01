{
  lib,
  cfg,
  pkgs,
  ...
}:
{
  config = lib.mkMerge [
    (lib.mkIf (cfg.desktop.enable && cfg.home.desktopApps.enable) {
      home.packages = with pkgs; [
        nemo-with-extensions
        gparted
      ];
    })

    (lib.mkIf (cfg.desktop.enable && cfg.home.pinta.enable) {
      home.packages = [ pkgs.pinta ];
    })
  ];
}
