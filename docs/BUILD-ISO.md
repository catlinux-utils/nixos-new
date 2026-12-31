# Building the Installer ISO

`hosts/installer` is a normal mkHost host built as the `iso` image. It boots
UEFI-only, autologins the passwordless `nixos` user into Hyprland, and ships
this repo at `~/github/nixos` for offline `nixos-install --flake`.

**Commit before building** — the ISO embeds the committed tree (`self`);
untracked/stale files mean the live env installs old configs.

## On NixOS

```bash
nixos-rebuild build-image --flake .#installer --image-variant iso
# artifact: ./result/iso/
# equivalent low-level form (what build-image runs; CI evals this derivation):
nix build .#nixosConfigurations.installer.config.system.build.images.iso
```

## On other distros

Needs Linux + Nix (flakes) + ~15 GB store space. Either:

```bash
# native daemon install (preferred on hardened distros), then:
nix --experimental-features "nix-command flakes" run \
  nixpkgs#nixos-rebuild -- build-image --flake .#installer --image-variant iso

# or in a container (result symlink lands on the host):
docker run -it --rm -v "$PWD":/repo -w /repo nixos/nix   # then run the nix command above
```

Flakes can also be made permanent (`experimental-features = nix-command flakes`
in `/etc/nix/nix.conf` + `systemctl restart nix-daemon`; SELinux distros need
the Nix manual's extra steps).

## Writing to USB

```bash
lsblk -dno NAME,SIZE,MODEL,TRAN   # whole USB disk, no partition
sudo dd if=result/iso/nixos-*.iso of=/dev/sdX bs=4M oflag=sync status=progress
```

Boot UEFI — there is no BIOS/CSM entry.

## Notes

- Cross-arch ISO (e.g. aarch64 on x86-64): `boot.binfmt.emulatedSystems` on
  the build machine (NixOS) or qemu-user binfmt (other distros).
- Optional ISO toggles in `hosts/installer/default.nix`: `compressImage`
  (zstd `.iso.zst`), `includeSystemBuildDependencies` (offline builds, large).
- The embedded repo copy is git-cleaned (no `.git`) — commit
  `hardware-configuration.nix` edits later from the booted host (INSTALL.md).
- Internals: volumeID `nixos-nixos-new` (≤32 chars, stage-1 mounts by it);
  squashfs zstd level 6.
