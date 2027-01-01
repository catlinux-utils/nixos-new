{
  imports = [
    ./hardware-configuration.nix
    # nixos-hardware quirks — replace with actual model
  ];

  cfg = {
    storage.btrfsMaintenance.enable = true;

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
