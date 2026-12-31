{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.cfg.desktop;
in
{
  options.cfg.desktop.enable = lib.mkEnableOption "shared desktop plumbing (fonts, portals, xdg)";

  config = lib.mkMerge [
    {
      # enabling two DEs is a hard error
      assertions = [
        {
          assertion =
            lib.count lib.id [
              cfg.gnome.enable
              cfg.hyprland.enable
              cfg.plasma.enable
            ] <= 1;
          message = "At most one desktop environment (gnome, hyprland, plasma) may be enabled.";
        }
      ];
    }

    (lib.mkIf cfg.enable {
      fonts = {
        enableDefaultPackages = true;
        packages = with pkgs; [
          nerd-fonts.jetbrains-mono
          nerd-fonts.symbols-only
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-color-emoji
        ];
      };

      programs.dconf.enable = true;

      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        config.common.default = [ "gtk" ];
      };

      environment.systemPackages = [ pkgs.xdg-user-dirs ];
    })
  ];
}
