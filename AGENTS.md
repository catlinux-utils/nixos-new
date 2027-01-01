# AGENTS.md

Operating manual for this repo. Roadmap: [PLAN.md](PLAN.md). Layout:
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Options: [docs/OPTIONS.md](docs/OPTIONS.md).

## What this is

NixOS flake for `desktop`, `laptop`, `server`, `wsl`, `desktop-lite` (desktop variant),
plus a live installer ISO (`installer`). Home Manager runs as a NixOS module; rebuilds
via `nh`. Custom options under `cfg.*`. Pins: nixpkgs **26.11**, Home Manager
**release-26.11**. Hosts run Lix.

## Hard rules

- **Never run system-mutating commands** (`nh os switch/test`, `nixos-rebuild switch`,
  image builds, service restarts) unless explicitly asked. Deploying is the user's
  action. Test live changes by launching from the repo path (e.g.
  `qs -p modules/home/desktop/hyprland/quickshell`).
- **Never claim a build/eval/fmt ran unless you ran it.** Before claiming: `nix flake
  check`, `nix fmt` (see `nix-validate` skill).
- **Never commit without explicit user approval.** Summarize changes, wait for go-ahead.
- Verify option names against the **pinned** nixpkgs/HM, not latest docs — strongest:
  raw branch sources (`NixOS/nixpkgs@nixos-26.11`, `nix-community/home-manager@release-26.11`),
  then search.nixos.org (release filter), then the store path. mynixos tracks current,
  not the pin.
- Secrets: consume by **file, never value** (`config.sops.secrets.<name>.path`) —
  anything interpolated into Nix lands in the world-readable store.

## Repo map

```
flake.nix              inputs + outputs; one mkHost call per host
lib/                   mkHost.nix (host assembly), importNixFiles.nix (auto-importer)
overlays/unstable.nix  pkgs.unstable.<pkg>
hosts/<name>/          default.nix (profile + cfg.* switches) + hardware-configuration.nix
hosts/common.nix       fleet git identity defaults (mkDefault)
hosts/desktop-lite.nix variant override module for desktop
hosts/installer/       ISO host; build: nixos-rebuild build-image --flake .#installer --image-variant iso
modules/nixos/         system features (auto-imported, cfg.* options) in category folders:
                       core/ boot/ desktop/ devices/ network/ security/ gaming/ services/
                       maintenance/; compat.nix, power.nix, sandbox.nix, home-options.nix at root
modules/home/          user features (auto-imported, option-less) in: apps/ cli/ desktop/
                       keys/ theming/; gaming.nix, home-tools.nix, xdg.nix at root
scripts/               nixos-disk, nixos-mount, nixos-format-part, nixos-copy-repo
wallpapers/            shared wallpapers (desktop, laptop, installer)
docs/                  ARCHITECTURE.md, OPTIONS.md, INSTALL.md, BUILD-ISO.md
```

Details (including the installer ISO) in ARCHITECTURE.md / BUILD-ISO.md — don't duplicate here.

## Nix style

- Smallest change that works. No unrequested options/abstractions.
- `nix fmt` (nixfmt-tree, RFC 101). Don't hand-format against it.
- `lib.mkEnableOption` / `lib.mkIf` / `lib.mkOption`.
- Option names: hyphenate only verbatim upstream names (`nix-ld`, `nix-index`,
  `input-remapper`…), else camelCase (`desktopApps`, `enable32Bit`). Toggles end `.enable`.
- One feature per file, named after it. Outgrown → folder of siblings (no `default.nix` inside).
- Category folders only organize the tree; options stay flat under `cfg.*`.
- Bleeding-edge packages only via `pkgs.unstable.<pkg>`. No extra nixpkgs inputs
  (exception: lanzaboote carries its own).
- Update flake `description` when hosts/scope change.
- Vendored configs (hyprland.lua, rofi.rasi, quickshell QML, matugen templates,
  wallpapers/) are verbatim — never generated/interpolated from Nix; must stay
  copyable off-NixOS, with hardcoded fallbacks for runtime-generated files
  (`~/.cache/theming/`, `~/.local/state/theming/`, outside HM).

## Feature-module pattern

1. File in the matching category folder — auto-imported recursively, no import edits.
   Never name a feature file `default.nix` / `hardware-configuration.nix` (skipped).
2. NixOS: `options.cfg.<feature>.enable = lib.mkEnableOption "..."`, config wrapped in
   `lib.mkIf config.cfg.<feature>.enable`.
3. Home: option-less, gate on `cfg.*`; declare options in
   `modules/nixos/home-options.nix`. One writer per settings key per feature folder.
4. Enable nothing by default; hosts flip switches in `hosts/<name>/default.nix`.
   A feature implying another sets its switch (`mkDefault` if overridable).

## Recipes (skills in `.agents/skills/` hold the step-by-step versions)

- **Add host**: `hosts/<name>/default.nix` + real `hardware-configuration.nix` from
  `nixos-generate-config` (never hand-write) + one `mkHost` line in `flake.nix`.
  `cfg.user.name`/`cfg.repo.remote` are fleet defaults in `hosts/common.nix`
  (`mkDefault`, overridable per host); `scripts/nixos-copy-repo` reads them via
  `nix eval`. Variants: override module + `extraModules`, not a new dir.
- **Add NixOS module**: pattern above; enable per host; document sub-options in OPTIONS.md.
- **Add home module**: pattern above; options in `home-options.nix`. HM backs up
  overwritten files (`backupFileExtension = "backup"`).
- **Wire a secret**: enable `cfg.secrets`, add key via `sops secrets/secrets.yaml`
  (commit encrypted only), declare `sops.secrets.<name>`, consume via `.path`.
  New host: append its age recipient (derived from SSH host key) to `.sops.yaml`,
  run `sops updatekeys`.

## Docs

One job each: PLAN (open work + decisions), TODO (actionable now), ARCHITECTURE
(how it fits), OPTIONS (every `cfg.*` option + per-host matrix), README (overview +
host table), this file (conventions). Use the `sync-docs` skill after changes;
update docs in the same change, keep them terse and current-state only —
no dated history/changelog prose.

## Commits

- Only with explicit approval (above).
- Terse conventional, subject-only, ≤50 chars, no period:
  `docs: add compat module (nix-ld, envfs, appimage)`. Body only if why isn't obvious.
- `flake.lock` conflicts: regenerate on a Nix machine, never hand-edit.
