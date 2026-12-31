{
  lib,
  config,
  ...
}:
{
  options.cfg.tailscale.enable = lib.mkEnableOption "tailscale (mesh VPN, remote access)";

  config = lib.mkIf config.cfg.tailscale.enable {
    services.tailscale = {
      enable = true;
      # first auth: run `tailscale up` once per host
      openFirewall = true;
      useRoutingFeatures = "client";
    };

    # first auth is interactive: run `tailscale up` once per host
  };
}
