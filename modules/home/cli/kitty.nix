{
  lib,
  osConfig,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.home.terminal.enable {
    programs.kitty = {
      enable = true;
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 11;
      };
      # relative include: kitty rejects absolute; missing file silently skipped
      settings.globinclude = "../../.cache/theming/kitty-colors.conf";
      settings.confirm_os_window_close = 0;
      settings.scrollback_lines = 10000;
      settings.enable_audio_bell = false;
      settings.background_opacity = "0.5";
    };
  };
}
