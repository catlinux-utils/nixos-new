# Caddy reverse proxy with automatic HTTPS via ACME (Let's Encrypt/ZeroSSL).
# Expects cfg.caddy.email for ACME registration; sites declared via extraConfig.
{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.caddy = {
    enable = lib.mkEnableOption "Caddy reverse proxy with automatic HTTPS (ACME)";
    email = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Email for ACME registration (Let's Encrypt/ZeroSSL). Required for automatic HTTPS.";
    };
    extraConfig = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Additional Caddyfile config appended to the generated one. Define your sites here.";
    };
    adminAddress = lib.mkOption {
      type = lib.types.str;
      default = "localhost:2019";
      description = "Admin API listen address (set empty string to disable).";
    };
  };

  config = lib.mkIf config.cfg.caddy.enable {
    services.caddy = {
      enable = true;
      email = config.cfg.caddy.email;
      # pinned nixpkgs has no services.caddy.adminAddress; admin is a Caddyfile global option
      globalConfig = "admin ${
        if config.cfg.caddy.adminAddress == "" then "off" else config.cfg.caddy.adminAddress
      }";
      extraConfig = ''
        ${config.cfg.caddy.extraConfig}
      '';
    };

    networking.firewall.allowedTCPPorts = [
      80
      443
    ];
  };
}
