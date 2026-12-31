{
  lib,
  config,
  ...
}:
{
  options.cfg.networking.resolved.enable =
    lib.mkEnableOption "systemd-resolved with DNS-over-TLS (Cloudflare upstreams)";

  config = lib.mkIf config.cfg.networking.resolved.enable {
    # suffix = TLS SNI per server
    networking.nameservers = [
      "1.1.1.1#one.one.one.one"
      "1.0.0.1#one.one.one.one"
      "2606:4700:4700::1111#one.one.one.one"
      "2606:4700:4700::1001#one.one.one.one"
    ];

    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNSOverTLS = true;
        LLMNR = false;
        MulticastDNS = false;
        DNSSEC = false;
        FallbackDNS = [
          "1.1.1.1"
          "8.8.8.8"
        ];
      };
    };
  };
}
