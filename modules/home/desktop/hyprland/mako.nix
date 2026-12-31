{
  lib,
  config,
  osConfig,
  pkgs,
  ...
}:
let
  # no wallpaper yet: packaged unit (missing -c would exit mako)
  themed = osConfig.cfg.home.theming.enable && osConfig.cfg.home.theming.wallpaper != null;
in
{
  config = lib.mkIf osConfig.cfg.desktop.hyprland.enable {
    services.mako.enable = true;

    # shadows packaged unit: must carry every packaged key or dbus activation breaks
    systemd.user.services.mako = lib.mkIf themed {
      Unit = {
        PartOf = [ "graphical-session.target" ];
        After = [
          "graphical-session.target"
          "matugen-palette.service"
        ];
      };
      Service = {
        Type = "dbus";
        BusName = "org.freedesktop.Notifications";
        ExecCondition = "/bin/sh -c '[ -n \"$WAYLAND_DISPLAY\" ]'";
        ExecStart = "${pkgs.mako}/bin/mako -c ${config.home.homeDirectory}/.cache/theming/mako.conf";
        ExecReload = "${pkgs.mako}/bin/makoctl reload";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
