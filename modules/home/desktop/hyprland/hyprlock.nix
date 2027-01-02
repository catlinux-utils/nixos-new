{
  lib,
  config,
  cfg,
  ...
}:
{
  config = lib.mkIf (cfg.desktop.hyprland.enable && cfg.home.hyprland.lock) {
    # colors only rgb()/rgba() - bare #hex does not parse; last $var wins, missing sources skipped
    programs.hyprlock.enable = true;

    xdg.configFile."hypr/hyprlock.conf".text = ''
      $lockFg = rgb(EBEFFE)
      $lockInner = rgba(18161A66)
      $lockOuter = rgb(707F9B)
      $lockCheck = rgb(C7D1FB)
      $lockFail = rgb(F37F97)

      source = ${config.home.homeDirectory}/.cache/theming/hyprlock-colors.conf
      source = ${config.home.homeDirectory}/.config/hypr/hyprlock-base.conf
    '';

    xdg.configFile."hypr/hyprlock-base.conf".text = ''
      general {
          disable_loading_bar = true
          grace = 5
          hide_cursor = true
          no_fade_in = false
      }

      background {
          path = screenshot
          blur_passes = 4
          blur_size = 16
      }

      label {
          text = $TIME
          font_color = $lockFg
          font_family = JetBrainsMono Nerd Font
          font_size = 96
          position = 0, 120
          halign = center
          valign = center
      }

      input-field {
          size = 300, 40
          outline_thickness = 2
          font_color = $lockFg
          inner_color = $lockInner
          outer_color = $lockOuter
          check_color = $lockCheck
          fail_color = $lockFail
          font_family = JetBrainsMono Nerd Font
          placeholder_text = Password…
          fade_on_empty = false
      }
    '';
  };
}
