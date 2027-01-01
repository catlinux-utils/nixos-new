{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.home.direnv.enable {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
