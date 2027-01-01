{
  lib,
  cfg,
  inputs,
  ...
}:
{
  imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

  config = lib.mkIf cfg.desktop.plasma.enable {
    programs.plasma = {
      enable = true;

      # overrideConfig unset: user KDE settings survive
      workspace.lookAndFeel = "org.kde.breezedark.desktop";
    };
  };
}
