{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.desktop.hyprland.enable {
    wayland.windowManager.hyprland = {
      enable = true;

      # uwsm owns activation; HM hyprland-session.target stays off
      systemd.enable = false;
    };

    # do NOT set settings/extraConfig: HM would generate the same path and fight the vendored file
    xdg.configFile."hypr/hyprland.lua".source = ./hyprland.lua;

    home.packages = [ pkgs.hyprshutdown ];

    xdg.configFile."uwsm/env".text = ''
      export ELECTRON_OZONE_PLATFORM_HINT=auto
      export NIXOS_OZONE_WL=1
    '';

    # pin terminal: fallback scan can pick kitty-open.desktop and error
    xdg.configFile."xdg-terminals.list".text = ''
      kitty.desktop
      -kitty-open.desktop
    '';
  };
}
