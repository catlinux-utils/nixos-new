{
  lib,
  config,
  osConfig,
  ...
}:
let
  current = "${config.home.homeDirectory}/.local/state/theming/current";
in
{
  config =
    lib.mkIf
      (
        osConfig.cfg.desktop.hyprland.enable
        && osConfig.cfg.home.theming.enable
        && osConfig.cfg.home.theming.wallpaper != null
      )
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
