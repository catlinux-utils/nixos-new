# upstream renamed services.ratbag -> services.ratbagd
{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.ratbagd.enable = lib.mkEnableOption "ratbagd + piper, gaming-mouse configuration";

  config = lib.mkIf config.cfg.ratbagd.enable {
    services.ratbagd.enable = true;

    environment.systemPackages = [ pkgs.piper ];
  };
}
