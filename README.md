# nixos-new

cat's NixOS configuration flake. One flake manages several machines plus a
live installer ISO. Home Manager is wired in as a NixOS module, rebuilds go
through `nh`, Nix implementation is Lix on nixpkgs **26.05** (`pkgs.unstable`
available via overlay).

All features are toggleable modules under `cfg.*`: hosts flip switches in
`hosts/<name>/default.nix` (variants via an override module, e.g.
`hosts/desktop-lite.nix`); modules stay machine-agnostic.

## Hosts

| Host | Role | Session |
|---|---|---|
| `desktop` | workstation | Hyprland |
| `desktop-lite` | `desktop` + override — no gaming, ollama, printing, kdeconnect, geolocation, tailscale | Hyprland |
| `laptop` | portable | GNOME |
| `server` | headless | none (SSH + Docker) |
| `wsl` | NixOS-WSL dev host | none |
| `installer` | live ISO — Hyprland via greetd autologin | Hyprland |

The installer is a regular host that builds as an image (no
`hardware-configuration.nix`; the `iso` variant owns the bootloader) and
embeds the **committed** repo at `~/github/nixos` in the live session —
commit before building. Build: [docs/BUILD-ISO.md](docs/BUILD-ISO.md).

```bash
nixos-rebuild build-image --flake .#installer --image-variant iso
```

## Usage

Flake lives at `cfg.nh.flakeDir` (`~/github/nixos` on real hosts):

```bash
nh os switch    # build & activate OS + Home Manager
nh os test      # activate without a boot entry
nh home switch  # user environment only
nh clean        # garbage-collect old generations (also weekly)
nix fmt         # format (RFC 101)
```

## Installation

Full guide: [docs/INSTALL.md](docs/INSTALL.md). Abridged from a live env:

```bash
git clone git@github.com:catlinux-utils/nixos-new.git && cd nixos-new
sudo ./scripts/nixos-disk                                  # partition + format
sudo ./scripts/nixos-mount                                 # mount at /mnt
sudo nixos-generate-config --show-hardware-config --root /mnt > hosts/desktop/hardware-configuration.nix
sudo nixos-install --flake .#desktop --root /mnt
sudo ./scripts/nixos-copy-repo desktop                     # repo onto target
reboot                                                     # then: nh os switch
```

Notes:

- From the installer ISO no clone is needed — the repo is at `~/github/nixos`
  (git-cleaned, no `.git`; re-clone/pull for history).
- User `cat` ships with initial password `cat` (`cfg.user.initialPassword`) —
  change on first login.
- Scripts: `nixos-disk`, `nixos-mount` (`--umount`), `nixos-format-part`,
  `nixos-copy-repo` — see INSTALL.md.

## Documentation

- [docs/INSTALL.md](docs/INSTALL.md) — installation guide
- [docs/BUILD-ISO.md](docs/BUILD-ISO.md) — building the installer ISO
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — how the flake fits together
- [docs/OPTIONS.md](docs/OPTIONS.md) — `cfg.*` option reference
