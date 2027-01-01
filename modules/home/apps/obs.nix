{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf (cfg.home.obs.enable && cfg.desktop.enable) {
    programs.obs-studio.enable = true;
  };
}
