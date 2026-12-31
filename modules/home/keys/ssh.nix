{
  lib,
  osConfig,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.home.ssh.enable {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      # top-level ssh aliases deprecated in HM - use settings
      settings."*" = {
        AddKeysToAgent = "yes";
        ControlMaster = "auto";
        ControlPersist = "10m";
      };
    };
  };
}
