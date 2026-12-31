# default NTP pool breaks NTS - point at Cloudflare NTS instead
{
  lib,
  config,
  ...
}:
{
  options.cfg.chrony.enable = lib.mkEnableOption "chrony time sync (services.chrony, NTS on)";

  config = lib.mkIf config.cfg.chrony.enable {
    services.chrony = {
      enable = true;
      enableNTS = lib.mkDefault true;
      servers = lib.mkDefault [ "time.cloudflare.com" ];
    };
  };
}
