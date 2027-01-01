{
  lib,
  cfg,
  pkgs,
  ...
}:
{
  config = lib.mkIf cfg.home.nix-index.enable {
    programs.nix-index = {
      enable = true;
      enableZshIntegration = true;
    };

    home.packages = [ pkgs.comma ];
  };
}
