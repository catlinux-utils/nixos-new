{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.home.git.enable {
    # delta has own programs.delta tree in 26.11
    programs.delta.enable = true;

    programs.gh.enable = true;

    programs.git = {
      enable = true;
      lfs.enable = true;
      settings = lib.mkMerge [
        { init.defaultBranch = "main"; }
        (lib.mkIf (cfg.home.git.name != null) {
          user.name = cfg.home.git.name;
        })
        (lib.mkIf (cfg.home.git.email != null) {
          user.email = cfg.home.git.email;
        })
      ];
    };
  };
}
