# pick at most one; GNOME mkDefaults ppd - tlp/auto-cpufreq collide with it
{
  lib,
  config,
  ...
}:
{
  options.cfg.power = {
    powerProfiles.enable = lib.mkEnableOption "power-profiles-daemon (the GNOME/KDE power governor)";

    tlp.enable = lib.mkEnableOption "TLP (battery-life tuned governor)";

    auto-cpufreq.enable = lib.mkEnableOption "auto-cpufreq (automatic governor)";

    thermald.enable = lib.mkEnableOption "thermald, the (Intel) temperature management daemon";

    # 26.11 name: services.logind.settings.Login.HandleLidSwitch
    lidSwitch = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "ignore"
          "poweroff"
          "reboot"
          "halt"
          "kexec"
          "suspend"
          "hibernate"
          "hybrid-sleep"
          "suspend-then-hibernate"
          "lock"
        ]
      );
      default = null;
      description = "What logind does when the lid closes (HandleLidSwitch); null leaves upstream's default (suspend).";
    };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion =
            lib.count lib.id [
              config.cfg.power.powerProfiles.enable
              config.cfg.power.tlp.enable
              config.cfg.power.auto-cpufreq.enable
            ] <= 1;
          message = "cfg.power: powerProfiles, tlp and auto-cpufreq are mutually exclusive — pick at most one governor";
        }
      ];
    }

    (lib.mkIf config.cfg.power.powerProfiles.enable {
      services.power-profiles-daemon.enable = true;
    })

    (lib.mkIf config.cfg.power.tlp.enable {
      services.tlp.enable = true;
    })

    (lib.mkIf config.cfg.power.auto-cpufreq.enable {
      services.auto-cpufreq.enable = true;
    })

    (lib.mkIf config.cfg.power.thermald.enable {
      services.thermald.enable = true;
    })

    (lib.mkIf (config.cfg.power.lidSwitch != null) {
      services.logind.settings.Login.HandleLidSwitch = config.cfg.power.lidSwitch;
    })
  ];
}
