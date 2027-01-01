{
  lib,
  cfg,
  pkgs,
  ...
}:
{
  config = lib.mkIf cfg.home.gpg.enable {
    programs.gpg.enable = true;

    # curses prompt works headless too
    services.gpg-agent = {
      enable = true;
      enableSshSupport = true;
      pinentry.package = pkgs.pinentry-curses;
    };
  };
}
