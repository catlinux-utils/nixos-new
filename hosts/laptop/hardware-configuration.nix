# PLACEHOLDER — replace with real `nixos-generate-config` output on this machine (Phase 2).
# Until the machine is installed, only the stateVersion marker and a
{ ... }:
{
  system.stateVersion = "26.05";

  fileSystems."/" = {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    options = [ "subvol=/@" ];
  };
}
