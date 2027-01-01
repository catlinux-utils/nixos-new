{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf (cfg.desktop.enable && cfg.home.mpv.enable) {
    programs.mpv.enable = true;
  };
}
