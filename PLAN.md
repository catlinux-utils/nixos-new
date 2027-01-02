# PLAN — nixos-new

Roadmap + decisions. Landed work is one line per item — code and
[docs/OPTIONS.md](docs/OPTIONS.md) are the truth for what exists. Immediate
tasks: [TODO.md](TODO.md). Conventions: [AGENTS.md](AGENTS.md).

## Goal

One flake for every machine: hosts (`desktop`, `laptop`, `server`, `wsl`,
`installer` ISO) assembled by `mkHost`; Home Manager as a NixOS module (one
`nh os switch` for OS + user); every feature behind `cfg.*.enable`, hosts flip
switches; nixpkgs 26.11 stable + `pkgs.unstable` overlay; Lix; `nh` for rebuilds.

## Constraints

- Validation runs on the nix-capable desktop. Never claim a check ran unless it did.
- `flake.lock` committed; regenerate only on a Nix machine, never hand-edit.
- First deploy per host: set `cfg.user.initialPassword` (or root's SSH key) first —
  otherwise the account is locked (no sudo/console login, nothing fixable remotely).

## Done (detail in code / OPTIONS.md)

- **Phase 1 scaffold**: flake, `mkHost`, auto-importer, unstable overlay, module
  trees in category folders, host profiles. Validated 2026-11-03 (`nix flake check`
  + `nix fmt` clean; fixes landed in the same change).
- **Phase 1.5 WSL**: `wsl` host registered (NixOS-WSL module, no hardware-config,
  boot/audio/graphics/network off). Installing the distro is optional — validation
  happens on the desktop now. If wanted: `wsl --install --from-file nixos.wsl`,
  clone on the Linux side (never `/mnt/c` — 9p), run `nix flake check` there.
- **Phase 2.1 / 2.2**: all standard modules + legacy-flake ports landed
  (firmware, storage/btrfs, bluetooth, printing, geolocation, tailscale,
  syncthing, hardening/fail2ban/monitoring, power, fprintd, peripherals,
  resolved-DoT, ollama, podman option, VS Code, KDE Connect, boot extras,
  quickshell bar replacing waybar, vendored `hyprland.lua`).
- **bluevein**: Bluetooth key-sync systemd service for dual-boot (not in
  nixpkgs; built from `github:meowrch/BlueVein`, uses its own NixOS module).
  Rides `cfg.bluetooth.enable` on `desktop` — no separate `cfg.bluevein`
  toggle. `services.bluevein.efiDevice` can be set per host to read
  Windows-paired keys from the ESP.
- **Phase 3**: GNOME/Hyprland home configs, dormant Plasma, CLI tools, theming
  (runtime matugen palette from wallpaper — superseded deferred Stylix).
- **Phase 4**: manual-dispatch CI — fmt check, flake check, per-host toplevel
  builds, ISO derivation eval, flake-update PR.
- **Phase 5**: installer ISO (greetd autologin, Hyprland, UEFI-only, repo embedded
  at `~/github/nixos`); lanzaboote Secure Boot live (UKI per generation, firmware
  enrollment optional); attic + auto-updates modules dormant; disk scripts
  (`nixos-disk`/`nixos-mount`/`nixos-format-part`); disko removed (unused,
  labels never matched the scripts — layouts live in hardware-configs).
- **Phase 7 (partial)**: sops-nix input, `secrets.nix` module, `.sops.yaml`
  rules, wire-a-secret recipe in AGENTS.md. Master key setup still open (below).

## Open

### Hardware (Phase 2)

- [ ] Replace placeholder `hardware-configuration.nix` with real
      `nixos-generate-config` output per machine (desktop done).
- [ ] nixos-hardware real model modules: `laptop`, `server` (desktop done:
      AMD GPU/CPU + board quirks, 2026-11-05).
- [ ] `server`: networking choice (static IP vs DHCP reservation;
      NetworkManager vs systemd-networkd); pick monitoring alert channel
      (dashboards alone don't page).
- [ ] Per-host disk/snapshot/backup combination — decide together per host.

### Optional later

- [ ] USB-test the installer ISO with one real install (built + VM-boot-tested).
- [ ] TPM2 LUKS auto-unlock (`measuredBoot.autoCryptenroll` + per-host `keyFile`);
      groundwork landed in `secure-boot.nix`.
- [ ] CI cache (Cachix/GH cache) if checks get slow.
- [ ] colmena/deploy-rs for remote deploys — deferred; `nh` by hand is fine at
      this scale, a deployer needs a nix-capable machine anyway.
- [ ] Server service candidates, one module each when wanted: caddy (ACME),
      adguardhome/blocky, jellyfin, forgejo/vaultwarden/paperless/nextcloud,
      home-assistant (pair with backup decision), qbittorrent, ddclient,
      postgresql/redis, samba/nfs, initrd network unlock.
      (chrony landed, server only.)
- [ ] Laptop candidates: hibernation, undervolt/throttled, sensor iio.
- [ ] Dormant toggles to enable per host when relevant: `cfg.updates.*`,
      `cfg.attic.*` (waits on sops key), monitoring trio.

### Secrets (Phase 7)

- [ ] Generate master age identity, back it up **off-repo** (losing it makes
      every committed secret unrecoverable), replace placeholder recipient in
      `.sops.yaml`. Blocks enabling `cfg.secrets` / attic / backup credentials.

## Decisions log

| Decision | Choice | Why |
|---|---|---|
| HM integration | NixOS module per host | one `nh os switch`; least moving parts |
| nixpkgs | 26.11 stable + unstable overlay | fewer breakages; escape hatch |
| Feature toggles | `cfg.*.enable` + `mkIf` | hosts differ without forking modules |
| Options namespace | unified `cfg.*` | neutral, greppable, no upstream collisions |
| Host assembly | `lib/mkHost.nix` | host = one dir + one flake line |
| Module discovery | recursive auto-importer | drop-in files, no import lists |
| Module tree | category folders (2026-10-30) | 40+ flat files unscannable; folders don't affect evaluation |
| Nix implementation | Lix | better errors; ships in pinned nixpkgs |
| `home.stateVersion` | central in `mkHost` | no HM default; must not follow pin bumps |
| journald | always-on `logging.nix` | unbounded journal silently fills disk |
| nixos-hardware | input, imported per host | per-model quirks; tracks master |
| Validation machine | local NixOS desktop (2026-11-04) | WSL distro no longer a prerequisite |
| Installer ISO | mkHost host building as image | one assembly path; full HM Hyprland live env |
| Secure Boot | lanzaboote v1.2.0, not following nixpkgs | `lzbt` absent from 26.11 |
| Disk layout | LUKS-on-Btrfs via install scripts (disko removed 2026-11-04) | scripts own formatting; disko labels mismatched |
| Stateless root | declined (2026-10-27) | doesn't fit workflow; persistent root stays |
| Deploy tooling | deferred | `nh` by hand fine at 4 hosts |

## Reference configs (mine for ideas, don't copy)

[nixos-hardware](https://github.com/NixOS/nixos-hardware) ·
[Misterio77/nix-config](https://github.com/Misterio77/nix-config) ·
[fufexan/dotfiles](https://github.com/fufexan/dotfiles) ·
[notashelf/nyx](https://github.com/NotAShelf/nyx) ·
[numtide/srvos](https://github.com/numtide/srvos) ·
[Stylix](https://github.com/danth/stylix) (superseded here by runtime theming)
