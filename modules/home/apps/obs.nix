{
  lib,
  osConfig,
  ...
}:
{
  config = lib.mkIf (osConfig.cfg.home.obs.enable && osConfig.cfg.desktop.enable) {
    programs.obs-studio.enable = true;
  };
}
