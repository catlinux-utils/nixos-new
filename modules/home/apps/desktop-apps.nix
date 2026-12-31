{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkMerge [
    (lib.mkIf (osConfig.cfg.desktop.enable && osConfig.cfg.home.desktopApps.enable) {
      home.packages = with pkgs; [
        nemo-with-extensions
        gparted
      ];
    })

    (lib.mkIf (osConfig.cfg.desktop.enable && osConfig.cfg.home.pinta.enable) {
      home.packages = [ pkgs.pinta ];
    })
  ];
}
