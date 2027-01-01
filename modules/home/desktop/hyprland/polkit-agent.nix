{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.desktop.hyprland.enable {
    services.hyprpolkitagent.enable = true;
  };
}
