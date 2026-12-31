{
  lib,
  osConfig,
  ...
}:
{
  config = lib.mkIf (osConfig.cfg.syncthing.enable && osConfig.cfg.desktop.enable) {
    services.syncthing.tray.enable = true;
  };
}
