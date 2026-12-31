# none open the firewall - reach via Tailscale/localhost; dashboards do not page
{
  lib,
  config,
  ...
}:
{
  options.cfg.monitoring = {
    nodeExporter.enable = lib.mkEnableOption "the Prometheus node exporter (metrics on port 9100)";

    netdata.enable = lib.mkEnableOption "the Netdata real-time dashboard (port 19999)";

    uptime-kuma.enable = lib.mkEnableOption "Uptime Kuma (localhost:3001, uptime checks + notifications)";
  };

  config = lib.mkMerge [
    (lib.mkIf config.cfg.monitoring.nodeExporter.enable {
      services.prometheus.exporters.node.enable = true;
    })

    (lib.mkIf config.cfg.monitoring.netdata.enable {
      services.netdata.enable = true;
    })

    (lib.mkIf config.cfg.monitoring.uptime-kuma.enable {
      services.uptime-kuma.enable = true;
    })
  ];
}
