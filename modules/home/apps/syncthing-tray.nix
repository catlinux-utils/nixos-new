{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf (cfg.syncthing.enable && cfg.desktop.enable) {
    services.syncthing.tray.enable = true;
  };
}
