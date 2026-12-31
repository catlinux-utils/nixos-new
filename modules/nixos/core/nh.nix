{
  lib,
  config,
  ...
}:
{
  options.cfg.nh.flakeDir = lib.mkOption {
    type = lib.types.path;
    default = /etc/nixos;
    description = ''
      Where this flake lives on the machine; used by nh via NH_FLAKE.
    '';
  };

  config = {
    programs.nh = {
      enable = true;
      # NH_FLAKE, not deprecated FLAKE
      flake = toString config.cfg.nh.flakeDir;
      clean = {
        enable = true;
        dates = "daily";
        extraArgs = "--keep 5 --keep-since 3d";
      };
    };

  };
}
