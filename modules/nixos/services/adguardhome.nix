# AdGuard Home — network-wide DNS filtering & blocking (ads, trackers, malware).
# Web UI on port 3000; DNS on 53 (TCP/UDP). Configure via UI or cfg.adguardhome.extraConfig.
{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.adguardhome = {
    enable = lib.mkEnableOption "AdGuard Home DNS filtering (network-wide ad/tracker/malware blocking)";
    interface = lib.mkOption {
      type = lib.types.str;
      default = "0.0.0.0";
      description = "Bind interface for DNS and Web UI.";
    };
    port = lib.mkOption {
      type = lib.types.port;
      default = 3000;
      description = "Web UI port.";
    };
    dnsPort = lib.mkOption {
      type = lib.types.port;
      default = 53;
      description = "DNS listen port (53 requires cap_net_bind_service; Caddy can't share 53).";
    };
    extraConfig = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Additional YAML config merged into AdGuardHome.yaml (advanced).";
    };
  };

  config = lib.mkIf config.cfg.adguardhome.enable {
    services.adguardhome = {
      enable = true;
      settings = {
        bind_host = config.cfg.adguardhome.interface;
        http = {
          address = config.cfg.adguardhome.interface;
          port = toString config.cfg.adguardhome.port;
        };
        dns = {
          bind_hosts = [ config.cfg.adguardhome.interface ];
          port = toString config.cfg.adguardhome.dnsPort;
        };
      };
    };

    networking.firewall.allowedTCPPorts = [
      config.cfg.adguardhome.port
      config.cfg.adguardhome.dnsPort
    ];
    networking.firewall.allowedUDPPorts = [ config.cfg.adguardhome.dnsPort ];
  };
}
