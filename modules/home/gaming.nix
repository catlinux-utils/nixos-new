{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.gaming.enable {
    home.packages = with pkgs; [
      prismlauncher
      protonup-qt
    ];
  };
}
