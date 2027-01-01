{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.desktop.gnome.enable {
    dconf.settings = {
      "org/gnome/desktop/interface" = {
        clock-show-weekday = true;
      };

      "org/gnome/desktop/peripherals/touchpad" = {
        tap-to-click = true;
      };
    };
  };
}
