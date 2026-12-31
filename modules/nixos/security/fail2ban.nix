{
  lib,
  config,
  ...
}:
{
  options.cfg.fail2ban = {
    enable = lib.mkEnableOption "fail2ban (brute-force banning; protects sshd)";

    ignoreIP = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = ''
        IPs/CIDRs fail2ban must never ban. Put the admin's own addresses here —
        upstream already whitelists loopback.
      '';
    };
  };

  config = lib.mkIf config.cfg.fail2ban.enable {
    services.fail2ban = {
      enable = true;
      inherit (config.cfg.fail2ban) ignoreIP;
      bantime-increment.enable = true;
    };
  };
}
