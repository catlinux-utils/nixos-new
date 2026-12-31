{
  lib,
  osConfig,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.home.tmux.enable {
    programs.tmux.enable = true;
  };
}
