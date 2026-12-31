{
  lib,
  config,
  ...
}:
{
  options.cfg.bluetooth.enable = lib.mkEnableOption "bluetooth (bluez stack)";

  config = lib.mkIf config.cfg.bluetooth.enable {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General.Experimental = true;
        Policy.AutoEnable = true;
      };
    };

    # gated on this same switch
  };
}
