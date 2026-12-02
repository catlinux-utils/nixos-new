{
  imports = [
    ./hardware-configuration.nix
    # nixos-hardware quirks — replace with actual model
  ];

  cfg = {
    storage.btrfs.enable = true;

    # identity — script-parsed (scripts/nixos-copy-repo); fullName/locale/git
    # commit identity fall back to the core option defaults + hosts/common.nix
    user = {
      name = "cat";
      fullName = "ThePolishcat";
    };
    repo.remote = "git@github.com:catlinux-utils/nixos-new.git";

    # features — headless: no desktop, no audio/graphics/NM; compat is nix-ld
    # only (vscode-server)
    boot.enable = true;
    boot.secureBoot.enable = true; # UKIs via lanzaboote; ESP at /efi
    boot.secureBoot.autoKeys.enable = true;
    ssh.enable = true;
    home.tmux.enable = true; # ssh sessions survive disconnects
    networking.resolved.enable = true;
    chrony.enable = true; # NTS time sync, replaces timesyncd
    # legacy fleet ran podman — flip to virtualisation.podman.enable to switch
    virtualisation.docker.enable = true;
    compat.nix-ld.enable = true;

    # standard defaults — PLAN.md §2.1 (headless subset)
    firmware.enable = true;
    storage.enable = true;
    tailscale.enable = true;
    syncthing.enable = true;

    # server hardening — PLAN.md §2.1
    hardening.enable = true;
    fail2ban.enable = true;
    # monitoring is opt-in per service (Tailscale/localhost reach):
    # cfg.monitoring.nodeExporter/.netdata/.uptime-kuma.enable
  };

  # first-install marker — do NOT bump together with the nixpkgs pin
  system.stateVersion = "26.05";
}
