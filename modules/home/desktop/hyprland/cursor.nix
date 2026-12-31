{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.desktop.hyprland.enable {
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
    };

    # separate env file: uwsm sources env-* at session start
    xdg.configFile."uwsm/env-hyprland".text = ''
      export HYPRCURSOR_THEME=Adwaita
      export HYPRCURSOR_SIZE=24
    '';
  };
}
