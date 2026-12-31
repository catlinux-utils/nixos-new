{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.home.nix-index.enable {
    programs.nix-index = {
      enable = true;
      enableZshIntegration = true;
    };

    home.packages = [ pkgs.comma ];
  };
}
