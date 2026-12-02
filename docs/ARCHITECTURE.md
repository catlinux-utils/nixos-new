# Architecture

How this flake is wired together. For the work queue see [../PLAN.md](../PLAN.md); for conventions
and recipes see [../AGENTS.md](../AGENTS.md).

> Status: implemented and validated — `nix flake check` + `nix fmt` clean on the desktop host
> (2026-11-03, see PLAN §1.10–§1.11); installer ISO built the same day. This document describes
> the design as it stands.

## Data flow

```
flake.nix
  ├─ inputs: nixpkgs (26.05) ◄── home-manager (release-26.05, follows nixpkgs)
  │          nixpkgs-unstable
  │          nixos-wsl (follows nixpkgs) — imported by the wsl host only
  │          sops-nix (follows nixpkgs) — secrets module (cfg.secrets.enable)
  │          plasma-manager (follows nixpkgs + home-manager) — HM module for the
  │            dormant plasma home config (no host enables cfg.desktop.plasma.enable yet)
  │          nixos-hardware (master) — per-device quirk modules, imported per host (Phase 2)
  │          lanzaboote (v1.2.0 — does NOT follow nixpkgs: brings its own nixos-unstable to
  │            build `lzbt`, absent from 26.05) — the UKI boot path: signed UKI per
  │            generation in ESP/EFI/Linux, discovered by signed systemd-boot; firmware
  │            Secure Boot optional (cfg.boot.secureBoot.enable, on everywhere but wsl)
  │
  ├─ overlays/unstable.nix ──────► pkgs.unstable.<pkg> available in every module
  │
  ├─ lib/mkHost.nix ──► nixosConfigurations.<host>
        ├─ hosts/common.nix        fleet git commit identity defaults (mkDefault)
        ├─ modules/nixos/          system feature modules (cfg.* options)
        ├─ hosts/<host>/           machine profile + hardware-configuration.nix
        └─ home-manager.nixosModules.home-manager
              └─ modules/home/     user feature modules
                    └─ read system switches via osConfig.cfg.*

  ├─ wallpapers/ ──► shared wallpaper collection (desktop, laptop, installer)

  ├─ hosts/installer ──► nixosConfigurations.installer — the live ISO: a mkHost
        host (Home Manager session for the profile's passwordless `nixos` user)
        that builds as an IMAGE: imports modules/nixos/ + upstream installer
        profiles, disables channel.nix/clone-config.nix (flake-aware live
        env), and adds the `iso` image variant (image.modules.iso →
        config.system.build.images.iso). greetd autologs the `nixos` user into the repo's
        Hyprland desktop at boot. Build on a Nix machine:
        `nixos-rebuild build-image --flake .#installer --image-variant iso` —
        CI evaluates the ISO derivation only, never builds it (the full desktop
        closure makes the image large)

nh (configured in modules/nixos/core/nh.nix, flake path = cfg.nh.flakeDir):
  nh os switch    builds & activates nixosConfigurations.<hostname>  (OS + Home Manager)
  nh home switch  user environment only
  nh clean        daily garbage collection (--keep 5 --keep-since 3d); nix.gc.automatic stays off
```

## Folder scheme (annotated)

See PLAN.md §1.2 for the tree — a Phase 1 baseline; later phases grew it, so treat the checkout
as the live reference. The load-bearing parts:

- **`lib/mkHost.nix`** — the only place host assembly happens. One host = one directory under
  `hosts/` + one line in `flake.nix`; a profile variant reuses a machine's directory and passes an
  override module via `extraModules` (`desktop-lite`). It sets `networking.hostName`, applies the
  unstable overlay, imports `hosts/common.nix`, `modules/nixos/` and `hosts/<name>/`, and wires
  `home-manager.nixosModules.home-manager`
  to the user named by `config.cfg.user.name` (with `home.username`/`home.homeDirectory` pinned to
  that user). Unmanaged files that HM takes over are backed up
  (`home-manager.backupFileExtension = "backup"`) instead of failing activation.
- **`lib/importNixFiles.nix`** — recursive importer used by both `default.nix` importers. It skips
  `default.nix` (would recurse) and `hardware-configuration.nix`. Consequence: **drop-in modules**
  — creating `modules/nixos/foo.nix` makes it active with zero import edits.
- **Category folders** — both module trees group feature files by domain:
  `modules/nixos/{core,boot,desktop,devices,network,security,gaming,services,maintenance}/` and
  `modules/home/{apps,cli,desktop,keys,theming}/`. The recursive importer flattens them, so a
  category is pure tree organisation — it never changes evaluation or the flat `cfg.*` option
  namespace. Standalone features (`compat.nix`, `power.nix`, `sandbox.nix`,
  `modules/nixos/home-options.nix`, `modules/home/{gaming,home-tools,xdg}.nix`) stay at the tree
  root.
- **`hosts/common.nix`** — fleet-wide git commit identity defaults (`mkDefault`, so a host can
  override). User/locale defaults stay in the core modules' `cfg.user.*`/`cfg.locale.*` options;
  `cfg.user.name`/`cfg.repo.remote` stay in each host file because `scripts/nixos-copy-repo` parses
  them without evaluating the flake.
- **`hosts/<name>/default.nix`** — the machine profile: hardware imports, host-specific overrides
  and feature switches in one `cfg = { ... }` tree. No implementation logic. The
  `wsl` host is the platform exception: it imports `nixosModules.wsl` via `specialArgs.inputs`
  and has no `hardware-configuration.nix` — NixOS-WSL owns boot and the filesystem.
- **`hosts/desktop-lite.nix`** — a variant override module for `desktop` (same machine, same
  hardware config) that force-disables gaming/ollama/printing/kdeconnect/geolocation/tailscale and
  re-sets `networking.hostName`; registered with `mkHost { hostname = "desktop"; extraModules = [ … ]; }`.
- **`hosts/<name>/hardware-configuration.nix`** — per-machine, generated at install time
  (`nixos-generate-config --show-hardware-config` against the mounted layout): initrd/kernel
  modules plus the `fileSystems` and LUKS initrd entries. Device paths come out
  machine-independent (`/dev/mapper/cryptroot`, disk UUIDs). Desktop/laptop: single
  `cryptroot`; server: `cryptroot` + `cryptdata` for `/var/lib` (docker, syncthing,
  backups). Btrfs scrub/balance is the shared `cfg.storage.btrfs.*` switch. TPM2-LUKS
  autoCryptenroll rides `cfg.boot.secureBoot`.
- **`hosts/installer/default.nix`** — the installer ISO: a normal mkHost host (full Home
  Manager session, greetd autologin into the uwsm Hyprland desktop, theming riding the shared
  `wallpapers/` set) that has no hardware-configuration.nix and builds as an IMAGE. It
  imports upstream `profiles/base.nix` + `profiles/installation-device.nix` via absolute
  `inputs.nixpkgs` references and `disabledModules` drops upstream's `channel.nix`/`clone-config.nix`
  (channel-era mechanisms at odds with flake installs). `cfg.user.name` points at the
  profile's passwordless `nixos` account so `core/users.nix` and Home Manager target it instead of
  creating a locked `cat` user. `cfg.boot` stays off — the ISO variant owns the loader.
  The flake's own source (`self`, passed through mkHost specialArgs) is copied to
  `/home/nixos/github/nixos` by an activation script at boot, so the live session can
  `nixos-install --flake ~/github/nixos#<host>` offline (the store path rides the image
  closure); the copy is git-cleaned — no `.git`. VM guest integrations (qemu-guest-agent,
  SPICE vdagent, open-vm-tools, Hyper-V + Xen daemons) let the ISO run as a guest for test
  installs; the live env no longer ships host-side VM tooling (qemu_full/virt-manager/libvirtd).
- **`modules/nixos/desktop/base.nix`** — shared desktop plumbing (fonts, portals, xdg). DE modules
  enable it themselves, so a host sets exactly one switch to get a working session; an `assertions`
  guard makes enabling two DEs fail evaluation.
- **Hyprland session flow** — the system side launches the session through uwsm
  (`programs.hyprland.withUWSM`; uwsm's module registers the
  "Hyprland (UWSM)" session entry for display managers by default, pointing at
  `/run/current-system/sw/bin/Hyprland`), which activates `graphical-session.target`. User units (the
  quickshell bar, hypridle, mako, hyprpaper, the polkit agent) bind to it from the home side
  (`modules/home/desktop/hyprland/`), so nothing is autostarted via `exec-once`. The session config
  itself is a plain vendored file (`modules/home/desktop/hyprland/hyprland.lua`, Hyprland's Lua config
  format) copied verbatim to `~/.config/hypr/` — kept interpolation-free so it doubles as a
  portable config for non-NixOS machines; the rofi launcher and its rasi follow the same pattern
  (with the rasi carrying an optional `?import` of the runtime palette overlay, so a machine
  without theming keeps its hardcoded colors).
  Hyprlock (spawned by
  hypridle's `lock_cmd`) authenticates through the `security.pam.services.hyprlock` service the
  system side creates; its conf is a two-source dispatcher — hardcoded fallback `$lock*` color
  variables, an optional matugen overlay that redefines them, then the sourced layout file. Hyprland's own HM systemd integration is disabled
  (`wayland.windowManager.hyprland.systemd.enable = false`) — uwsm owns target activation.
- **Runtime theming flow** — `modules/home/theming/palette.nix` (rides `cfg.home.theming.enable` + a
  wallpaper): **matugen** (`pkgs.unstable.matugen` — 26.05 pins 4.0.0, which lacks `--prefer`)
  extracts a Material-You palette from the running wallpaper and renders the vendored templates
  in `modules/home/theming/templates/` (bar palette JSON, kitty colors, mako config, rofi color
  overlay, hyprlock color variables, zsh prompt colors, gtk3/gtk4 css, kvantum theme for qt) —
  most into `~/.cache/theming/`, the gtk css and the kvantum theme straight into `~/.config`
  (paths HM deliberately doesn't manage, since store symlinks can't be overwritten at runtime).
  Every invocation
  shares one `matugenFlags` binding: `-m dark -t scheme-fidelity --prefer saturation` — fidelity
  keeps the wallpaper's own hue at high chroma (the default tonal-spot washes every role into
  one gray-blue family), and `--prefer` picks the dominant color headlessly. The kitty template
  themes only the terminal chrome (bg/fg/selection/cursor/borders/tabs) and leaves the ANSI
  slots unset: Material roles are tone-80 pastels that wash out as terminal colors, so kitty's
  default vivid palette survives theming. The zsh template feeds the catlinux prompt theme's
  `CATLINUX_*` variables (the theme sources the generated file and keeps hardcoded fallbacks
  for machines without it). The running wallpaper is a *copied state file*
  (`~/.local/state/theming/current`): hyprpaper loads it from a verbatim-written 0.8.x-format
  hyprlang conf (HM's settings renderer still targets the removed `preload`/`wallpaper=`
  syntax), the `wallswitch` script (also wired as waypaper's `post_command`) overwrites
  the copy on every pick and then restarts `hyprpaper.service` — the pinned pair (hyprctl 0.55 +
  hyprpaper 0.8) is protocol-incompatible, so IPC switching can't work — and re-renders the
  palette; a login oneshot seeds it from the host's install-time default
  (`cfg.home.theming.wallpaper`, a member of the shared `wallpapers/` set
  installed to `~/Pictures/Wallpapers/` for the waypaper GUI) exactly once. `Theme.qml` reads
  the palette JSON at runtime with the hand-tuned colors as fallbacks, so the vendored assets
  stay copyable and generated files never overlap HM-managed paths.

## The option tree

All switches live under the flat `cfg.*` namespace. The complete reference — every option with
type, default, effect and which hosts set it — lives in [OPTIONS.md](OPTIONS.md); when an option
is added, changed or a host wiring flips, update that file in the same change (the sync-docs
skill covers it).

## The `osConfig` bridge

Because Home Manager is integrated as a NixOS module, home modules evaluate in the same module
system as the host and receive `osConfig` (the host's final config). Home modules are
**option-less** — every knob they gate on lives in the host's `cfg.*` tree (home-feature options
are declared in `modules/nixos/home-options.nix`), read via `osConfig`:

```nix
# modules/home/desktop/hyprland/session.nix
config = lib.mkIf osConfig.cfg.desktop.hyprland.enable { ... };
```

Rule of thumb: the *system* decides whether a feature exists and what its options are; the *home*
layer adds user-facing configuration for it. Hosts set both sides through the same flat `cfg.*`
namespace. Some home modules ride a system switch with no option of their own — e.g.
`brave.nix`, `theming.nix`, `vscode.nix` and `mpv.nix` gate on `cfg.desktop.enable`,
`gnome.nix` on `cfg.desktop.gnome.enable` (like the `hyprland/` folder), so headless hosts don't
carry GUI software; `palette.nix` additionally requires `cfg.home.theming.enable` and a set
wallpaper.

## Unstable overlay

`overlays/unstable.nix` (applied by `mkHost`) exposes a second package set as `pkgs.unstable`.
Any module — system or home (via `useGlobalPkgs = true`) — can pin a bleeding-edge package with
`pkgs.unstable.<name>` while everything else stays on stable 26.05. This is the only unstable
mechanism; don't add alternate import paths.

## Host assembly walkthrough (what `nh os switch` evaluates)

1. `flake.nix` output `nixosConfigurations.<hostname>` ← `mkHost { hostname = "<hostname>"; }`
2. `mkHost` builds `lib.nixosSystem` with: hostname, unstable overlay, `modules/nixos/` (all
   feature modules, inert until switched on), `hosts/<hostname>/` (hardware + switches), and the
   Home Manager module whose `users.<name>` imports `modules/home/`.
3. Host switches (e.g. `desktop`: Hyprland) cascade — DE module pulls in `desktop/base.nix`,
   `mkDefault`s graphics/audio on.
4. nh finds the flake via `programs.nh.flake` (`cfg.nh.flakeDir`, which sets `NH_FLAKE`)
   and applies the config for the current hostname.
5. `installer` rides the same path (mkHost) but builds as an image, not a switch
   target: `build-image --image-variant iso` (see the folder-scheme bullet).
