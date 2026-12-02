# Phase 1.5 — WSL dev host: validates the flake locally from Windows (see
# PLAN.md). Never touch boot.loader* here — WSL owns boot, networking is
# Windows-side, WSLg provides graphics/audio.
{
  inputs,
  config,
  ...
}:
{
  imports = [ inputs.nixos-wsl.nixosModules.wsl ];

  system.stateVersion = "26.05"; # first-install marker

  wsl = {
    enable = true;
    # must agree with the user modules/nixos/core/users.nix creates
    defaultUser = config.cfg.user.name;
  };

  cfg = {
    # identity — script-parsed (scripts/nixos-copy-repo); fullName/locale/git
    # commit identity fall back to the core option defaults + hosts/common.nix
    user = {
      name = "cat";
      fullName = "ThePolishcat";
    };
    repo.remote = "git@github.com:catlinux-utils/nixos-new.git";

    # drives nh — must stay on the WSL Linux fs; /mnt/c is too slow for nix
    nh.flakeDir = "/home/${config.cfg.user.name}/nixos";

    # dev host: boot/networking/audio/graphics off (WSL and the Windows side
    # own them). No firewall: nftables here would only block Windows→WSL
    # access. NixOS-WSL gives passwordless sudo — no initialPassword needed
    # before the first `nh os switch`.
    networking.firewall.enable = false;
    compat.nix-ld.enable = true; # vscode-server (VS Code WSL remote)
  };
}
