# Installation Guide

Install from the installer ISO ([BUILD-ISO.md](BUILD-ISO.md)) or any live Linux.

| Script | Purpose |
|---|---|
| `scripts/nixos-disk` | Interactive/flag-driven partition + format (LUKS + Btrfs/ext4/xfs) |
| `scripts/nixos-format-part` | Format existing partitions individually (`-i` interactive) |
| `scripts/nixos-mount` | Mount prepared disk at `/mnt`; `--umount` unmounts + closes LUKS |
| `scripts/nixos-copy-repo` | Copy repo onto target (`~/github/nixos` of `cfg.user.name`) |

## Quick start (interactive)

Scripts pick the disk themselves (`nixos-disk`/`nixos-format-part -i` prompt;
`nixos-mount` auto-detects the disk carrying `cryptroot`).

```bash
sudo ./scripts/nixos-disk        # new disk — or: sudo ./scripts/nixos-format-part -i (existing partitions)
sudo ./scripts/nixos-mount

# --root /mnt is REQUIRED (limits scan to target; without it the live
# session's own mounts land in the config and it won't boot). sudo for the
# btrfs probe; redirect stays in your shell so the file is yours:
sudo nixos-generate-config --show-hardware-config --root /mnt > hosts/desktop/hardware-configuration.nix

sudo nixos-install --flake .#desktop --root /mnt
sudo ./scripts/nixos-copy-repo desktop
reboot
```

## Non-interactive

Flag-driven formatting takes an explicit disk (destructive — no auto-guess).
Find it first: `lsblk -dno NAME,SIZE,MODEL,TRAN,TYPE` / `ls /dev/disk/by-id/`.

```bash
# single encrypted root (add --root-size/--home-size/--encrypt-home for separate /home)
sudo ./scripts/nixos-disk \
  --encrypt-root yes --encrypt-home no --encrypt-swap yes \
  --fs-root btrfs --fs-home btrfs --fs-boot vfat \
  --swap-size 8G --boot-size 1G /dev/disk/by-id/<disk-id>

# server layout (cryptroot 100G + cryptdata for /var/lib)
sudo ./scripts/nixos-disk --layout server /dev/disk/by-id/<disk-id>

# existing partitions:
sudo ./scripts/nixos-format-part \
  -p ESP=/dev/disk/by-id/<id>-part1 -p cryptroot=/dev/disk/by-id/<id>-part2 \
  -f ESP=vfat -f cryptroot=btrfs -e ESP=no -e cryptroot=yes \
  -l cryptroot=cryptroot -s cryptroot="@ @home @snapshots @log @nix" \
  -m cryptroot=/mnt -y

sudo ./scripts/nixos-mount
sudo nixos-install --flake .#desktop --root /mnt
```

Layouts: **auto** = ESP 1G + cryptroot (rest) [+ cryptswap], Btrfs subvolumes
`@ @home @snapshots @log @nix`; **server** adds `cryptdata` with `docker`,
`containers`, `syncthing`, `backups`, `libvirt` under `/var/lib`. All LUKS2,
labeled (`ESP`, `cryptroot`, `crypthome`, `cryptdata`, `cryptswap`) for
auto-detection. Full flags: `nixos-disk --help`, `nixos-format-part --help`.

## After reboot

The repo is at `~/github/nixos` (copied pre-reboot; origin + tracking
preconfigured, but no history). First sync, keeping your generated config:

```bash
cd ~/github/nixos
gh auth login        # once per machine: SSH key + browser code (ssh -T git@github.com to verify)
git add -A && git commit -m "feat(desktop): generated hardware configuration"
git fetch origin && git rebase origin/main   # on conflict keep YOUR generated file, then rebase --continue
git push             # no local changes? plain `git pull` is enough
nh os switch --dry && nh os switch
```

No installer flow? Clone instead: `gh repo clone catlinux-utils/nixos-new ~/github/nixos`.

Notes:

- Set `cfg.user.initialPassword` before first login, or the account is locked
  until `passwd` from a root shell.
- `wsl` needs no hardware-config — NixOS-WSL owns boot/fs; its flake lives on
  the Linux side (`/home/cat/nixos`), never `/mnt/c` (9p too slow).
- Hardware-config comes from the mounted layout (`/dev/mapper/cryptroot` +
  UUIDs, machine-independent). Generate per host (`laptop`, `server` too);
  commit from the booted host — the live copy has no `.git`.
- TPM2 auto-unlock: `cfg.boot.secureBoot.measuredBoot.autoCryptenroll`
  (needs Secure Boot + TPM2). Swap: encrypted partition or Btrfs swapfile.
