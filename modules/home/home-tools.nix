{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.home.tools.enable {
    programs.home-manager.enable = true;
  };
}
