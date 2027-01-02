{
  lib,
  config,
  inputs,
  ...
}:
{
  options.cfg.bluetooth.enable = lib.mkEnableOption "bluetooth (bluez stack)";

  # BlueVein module (not in nixpkgs; ships its own flake). Imported so its
  # services.bluevein.* options exist; the systemd service only runs when
  # services.bluevein.enable is set below, gated on the bluetooth switch.
  imports = [ inputs.bluevein.nixosModules.default ];

  config = lib.mkIf config.cfg.bluetooth.enable {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General.Experimental = true;
        Policy.AutoEnable = true;
      };
    };

    # BlueVein rides the bluetooth switch — no separate cfg.bluevein toggle.
    services.bluevein.enable = true;
  };
}
