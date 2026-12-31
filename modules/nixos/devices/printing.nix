{
  lib,
  config,
  ...
}:
{
  options.cfg.printing.enable = lib.mkEnableOption "printing (CUPS) and scanning (SANE)";

  config = lib.mkIf config.cfg.printing.enable {
    services.printing.enable = true;

    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    hardware.sane.enable = true;
    users.users.${config.cfg.user.name}.extraGroups = [
      "scanner"
      "lp"
    ];
  };
}
