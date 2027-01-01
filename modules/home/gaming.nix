{
  lib,
  cfg,
  pkgs,
  ...
}:
{
  config = lib.mkIf cfg.gaming.enable {
    home.packages = with pkgs; [
      prismlauncher
      protonup-qt
    ];
  };
}
