{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.home.neovim.enable {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };

    xdg.desktopEntries.nvim = {
      name = "Neovim";
      genericName = "Text Editor";
      exec = "nvim %F";
      terminal = true;
      categories = [
        "Utility"
        "TextEditor"
      ];
    };
  };
}
