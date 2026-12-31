{
  lib,
  osConfig,
  ...
}:
{
  config = lib.mkIf (osConfig.cfg.desktop.enable && osConfig.cfg.home.mpv.enable) {
    programs.mpv.enable = true;
  };
}
