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

        # HM unit lacks the binary on PATH - waypaper then finds no backend
        home.packages = [ config.services.hyprpaper.package ];

        # 0.8 conf verbatim: HM renderer targets removed syntax; switching via wallswitch (protocol-incompatible pins, no IPC)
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
