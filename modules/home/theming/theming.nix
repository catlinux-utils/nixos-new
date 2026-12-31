{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.desktop.enable {
    # without this, dconf.settings are silently dropped
    dconf.enable = true;

    gtk.enable = true;
    gtk.colorScheme = "dark";

    # adw-gtk3: GTK3 Adwaita ignores named colors, this replica takes the palette
    gtk.theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3-dark";
    };

    gtk.font = {
      name = "Noto Sans";
      size = 10;
    };

    gtk.iconTheme = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
    };

    # platformTheme.package REPLACES auto-detected: list qtct + wayland decorations or gray titlebars
    qt = {
      enable = true;
      platformTheme = {
        name = "qtct";
        package = with pkgs; [
          libsForQt5.qt5ct
          qt6Packages.qt6ct
          qadwaitadecorations
          qadwaitadecorations-qt6
        ];
      };
      style.name = "kvantum";
      qt5ctSettings = {
        Appearance = {
          style = "kvantum";
          icon_theme = "Adwaita";
        };
        Fonts.general = ''"Noto Sans,10"'';
      };
      qt6ctSettings = {
        Appearance = {
          style = "kvantum";
          icon_theme = "Adwaita";
        };
        Fonts.general = ''"Noto Sans,10"'';
      };
    };

    xdg.configFile."Kvantum/kvantum.kvconfig".text = ''
      [Theme]
      theme=matugen
    '';
  };
}
