# fleet defaults (mkDefault); hosts override per-machine when different.
# cfg.user.name / cfg.repo.remote are read by scripts/nixos-copy-repo via
# `nix eval` (no longer sed-parsed from the host file).
{
  lib,
  ...
}:
{
  cfg.user.name = lib.mkDefault "cat";
  cfg.user.fullName = lib.mkDefault "cat";

  cfg.repo.remote = lib.mkDefault "git@github.com:catlinux-utils/nixos-new.git";

  cfg.home.git = {
    name = lib.mkDefault "cat";
    email = lib.mkDefault "88453875+PolskiKocurek@users.noreply.github.com";
  };
}
