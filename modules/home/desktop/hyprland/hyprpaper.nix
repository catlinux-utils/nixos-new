{
  lib,
  config,
  cfg,
  ...
}:
let
  current = "${config.home.homeDirectory}/.local/state/theming/current";
in
{
  config =
    lib.mkIf
      (cfg.desktop.hyprland.enable && cfg.home.theming.enable && cfg.home.theming.wallpaper != null)
      {
        services.hyprpaper.enable = true;

        # 0.8 conf verbatim: HM renderer targets removed syntax; wallswitch switches via hyprctl IPC
        xdg.configFile."hypr/hyprpaper.conf".text = ''
          splash = false
          ipc = true

          wallpaper {
              monitor =
              path = ${current}
          }
        '';
      };
}
