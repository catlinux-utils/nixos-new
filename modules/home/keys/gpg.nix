{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.home.gpg.enable {
    programs.gpg.enable = true;

    # ssh-agent support pairs with the keys-only OpenSSH server
    # (modules/nixos/network/ssh.nix)
    services.gpg-agent = {
      enable = true;
      enableSshSupport = true;
      # curses prompt works on every host, GUI or headless
      pinentry.package = pkgs.pinentry-curses;
    };
  };
}
