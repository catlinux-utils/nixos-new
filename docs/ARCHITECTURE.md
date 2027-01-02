# Architecture

How this flake is wired. Roadmap: [../PLAN.md](../PLAN.md). Conventions:
[../AGENTS.md](../AGENTS.md). Every `cfg.*` option: [OPTIONS.md](OPTIONS.md).

## Data flow

```
flake.nix
  ├─ inputs: nixpkgs (26.11) ◄── home-manager (release-26.11), nixos-wsl (wsl only),
  │          sops-nix (cfg.secrets), plasma-manager (dormant Plasma), nixos-hardware
  │          (per-host quirks), lanzaboote (own nixpkgs — needs lzbt, absent in 26.11)
  ├─ overlays/unstable.nix ──► pkgs.unstable.<pkg> everywhere
  ├─ lib/mkHost.nix ──► nixosConfigurations.<host>
  │     ├─ hosts/common.nix      fleet git identity (mkDefault)
  │     ├─ modules/nixos/        system features (cfg.* options)
  │     ├─ hosts/<host>/         machine profile + hardware-configuration.nix
  │     └─ home-manager ──► modules/home/  (reads cfg.*)
  ├─ wallpapers/ ──► shared collection (desktop, laptop, installer)
  └─ hosts/installer ──► mkHost host built as the `iso` image (see BUILD-ISO.md)
```

`nh` (in `modules/nixos/core/nh.nix`) uses `cfg.nh.flakeDir` (`NH_FLAKE`);
`nh clean` owns GC (`nix.gc.automatic` off).

## Key pieces

- **`lib/mkHost.nix`** — sole host assembler. Sets hostname, unstable overlay,
  imports `hosts/common.nix` + `modules/nixos/` + `hosts/<name>/`, wires HM
  (user = `cfg.user.name`, `home.stateVersion = "26.11"` centrally,
  `backupFileExtension = "backup"` so HM takeovers back up instead of failing).
  Variants pass `extraModules` (e.g. `desktop-lite`).
- **`lib/importNixFiles.nix`** — recursive importer; skips `default.nix` /
  `hardware-configuration.nix`. Dropping a file in creates a live module.
- **Category folders** (`modules/nixos/{core,boot,desktop,...}/`,
  `modules/home/{apps,cli,desktop,...}/`) — tree organisation only; options
  stay flat in `cfg.*`, evaluation unchanged.
- **`hosts/<name>/default.nix`** — profile: hardware imports + overrides +
  `cfg.*` switches, no logic. `cfg.user.name`/`cfg.repo.remote` stay explicit
  (`scripts/nixos-copy-repo` parses them without evaluating). Exception: `wsl`
  (NixOS-WSL owns boot/fs, no hardware-config).
- **`hosts/<name>/hardware-configuration.nix`** — generated per machine
  (LUKS + fileSystems for the mounted layout, machine-independent paths).
  Server adds `cryptdata` for `/var/lib`. Btrfs maintenance: `cfg.storage.btrfsMaintenance.*`.
- **`modules/nixos/desktop/base.nix`** — shared desktop plumbing; DE modules
  enable it (one switch per host; two DEs fail eval via assertion).

## The `cfg` bridge

HM is a NixOS module, so home modules receive the host's final `cfg` tree
directly (injected via `mkHost`'s `extraSpecialArgs`). Home modules declare
**no options** — they gate on `cfg.*`:

```nix
config = lib.mkIf cfg.desktop.hyprland.enable { ... };
```

System side owns switches/options (home-feature options live in
`modules/nixos/home-options.nix`); home side adds user config. Some home
modules ride a system switch with no option of their own (`brave`, `vscode`,
`theming`, `mpv` on `cfg.desktop.enable`; `gnome`/`hyprland/` on their DE
switch) so headless hosts carry no GUI software.

## Hyprland session & theming

- Session launches via uwsm (`programs.hyprland.withUWSM`), activating
  `graphical-session.target`; bar/idle/mako/hyprpaper/polkit bind to it as
  user units (no `exec-once`). HM's own systemd integration is disabled.
- Config is vendored verbatim: `hyprland.lua`, `rofi.rasi`, quickshell QML
  under `modules/home/desktop/hyprland/` — interpolation-free, copyable off-NixOS.
  Hyprlock authenticates via the system-side PAM service; its conf falls back
  to hardcoded colors when no palette overlay exists.
- **Runtime theming** (`palette.nix`, behind `cfg.home.theming.enable` +
  wallpaper): matugen extracts a Material-You palette from the running
  wallpaper (`-m dark -t scheme-fidelity --prefer saturation`) and renders
  vendored templates into `~/.cache/theming/` (gtk css + kvantum straight to
  `~/.config`). These paths are deliberately outside HM (store symlinks can't
  be overwritten at runtime). Running wallpaper is a copied state file
  (`~/.local/state/theming/current`), seeded once from
  `cfg.home.theming.wallpaper`; `wallswitch` overwrites it and re-renders.
  `wallswitch` runs the image through `walltrim` to center-crop it to the
  target monitor aspect ratio (the overlay passes its screen size; the CLI
  defaults to the focused Hyprland monitor) and leaves it as-is when the
  proportions already match. Applying an image with different proportions
  from a switcher opens the full-screen trim editor instead: the selected
  monitor-aspect crop region can be dragged and resized before
  `walltrim`/`wallswitch` apply that explicit crop; each tile/card also has
  a trim button for a custom crop regardless of ratio. Confirming hides the
  switcher UI immediately; chosen crops are saved per image path/Wallhaven
  URL in `~/.local/state/theming/crops.json` so later clicks apply the saved
  cut directly, and trimmed output is cached under `~/.cache/theming/trim/`.
  `Theme.qml` reads the palette JSON with hardcoded fallbacks. The quickshell background switcher
  overlay (`SUPER+SHIFT+W`) lists local picks from `~/Pictures/Wallpapers/`
  and applies them through `wallswitch`. The command center also hosts a
  Wallhaven browser (search + composable category/purity/resolution/ratio/
  sort filters) that saves picks to `~/Pictures/Wallpapers/` via
  `wallhaven-get` and can apply them through `wallswitch`; saved filenames
  include the wallpaper's top tags (fetched
  from the Wallhaven API), all tags are embedded in the file's XMP Subject
  metadata, purity is stored in XMP Label, and the background switcher
  searches both and can hide or blur NSFW entries; the helper also works
  from the CLI. NSFW searches require an
  API key saved from the overlay's key panel to `~/.config/wallhaven/api-key`
  (runtime file, outside Nix/HM); without one the overlay blocks the request
  and prompts for a key. The command center stacks media, volume,
  quick-action tiles and the calendar in one vertical panel, with action
  details and matching keybind hints on the tiles; the quickshell `shell` IPC
  target (`qs ipc call shell toggleIdle|toggleBinds|toggleWallhaven|
  toggleBackground`, bound to SUPER+SHIFT+I/K/H/W) drives the same toggles. The
  Keybinds overlay groups Hyprland binds by category with search, keycap
  combos and command details. The right-hand bar area (media, stats, clock)
  takes its hue and saturation from the wallpaper-derived accents at a fixed
  high lightness, with a stronger accent variant for icons, so text stays
  bright while clearly carrying the theme color.

## Unstable overlay

`overlays/unstable.nix` (applied by `mkHost`) exposes `pkgs.unstable.<name>`
in every module (HM via `useGlobalPkgs`). The only unstable mechanism —
don't add alternate import paths.

## Host assembly (`nh os switch`)

1. `flake.nix` → `mkHost { hostname = ...; }` per host.
2. `mkHost` builds `nixosSystem`: hostname, overlay, `modules/nixos/`
   (inert until switched on), `hosts/<host>/`, HM importing `modules/home/`.
3. Host switches cascade (DE module pulls `desktop/base.nix`, `mkDefault`s
   graphics/audio).
4. `nh` finds the flake via `cfg.nh.flakeDir` and applies this hostname.
   `installer` follows the same path but builds as an image.
