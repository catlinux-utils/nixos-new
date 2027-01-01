{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.home.tmux.enable {
    programs.tmux.enable = true;
  };
}
