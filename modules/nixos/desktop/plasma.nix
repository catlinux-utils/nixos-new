{
  lib,
  config,
  ...
}:
{
  options.cfg.desktop.plasma.enable = lib.mkEnableOption "KDE Plasma 6 (SDDM)";

  config = lib.mkIf config.cfg.desktop.plasma.enable {
    cfg.desktop.enable = true;
    cfg.graphics.enable = lib.mkDefault true;
    cfg.audio.enable = lib.mkDefault true;

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
    };
    services.desktopManager.plasma6.enable = true;
  };
}
