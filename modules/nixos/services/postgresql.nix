# PostgreSQL database server — opt-in per host (server).
# Data dir at /var/lib/postgresql; service user `postgres`.
{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.postgresql = {
    enable = lib.mkEnableOption "PostgreSQL database server";
    version = lib.mkOption {
      type = lib.types.str;
      default = "16";
      description = "PostgreSQL major version (e.g. \"16\", \"15\").";
    };
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.postgresql_16;
      description = "PostgreSQL package (overrides version if set).";
    };
    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/var/lib/postgresql";
      description = "Data directory.";
    };
    authentication = lib.mkOption {
      type = lib.types.str;
      default = "md5";
      description = "Authentication method for local connections (trust/md5/scram-sha-256).";
    };
    extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra lines appended to postgresql.conf.";
    };
  };

  config = lib.mkIf config.cfg.postgresql.enable {
    services.postgresql = {
      enable = true;
      package = config.cfg.postgresql.package;
      dataDir = config.cfg.postgresql.dataDir;
      authentication = config.cfg.postgresql.authentication;
      extraConfig = config.cfg.postgresql.extraConfig;
      ensureDatabases = [ "postgres" ];
      ensureUsers = {
        postgres = {
          password = null;
        }; # peer auth for local postgres user
      };
    };

    networking.firewall.allowedTCPPorts = [ 5432 ];
  };
}
