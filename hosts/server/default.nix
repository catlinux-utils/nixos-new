{
  imports = [
    ./hardware-configuration.nix
    # nixos-hardware quirks — replace with actual model
  ];

  cfg = {
    storage.btrfs.enable = true;

    # identity: script-parsed (nixos-copy-repo); rest falls back to defaults
    user = {
      name = "cat";
      fullName = "cat";
    };
    repo.remote = "git@github.com:catlinux-utils/nixos-new.git";

    boot.enable = true;
    boot.secureBoot.enable = true;
    boot.secureBoot.autoKeys.enable = true;
    ssh.enable = true;
    home.tmux.enable = true;
    networking.resolved.enable = true;
    chrony.enable = true;
    virtualisation.docker.enable = true;
    compat.nix-ld.enable = true;

    firmware.enable = true;
    storage.enable = true;
    tailscale.enable = true;
    syncthing.enable = true;

    hardening.enable = true;
    fail2ban.enable = true;
  };

  # first-install marker — do NOT bump together with the nixpkgs pin
  system.stateVersion = "26.05";
}
