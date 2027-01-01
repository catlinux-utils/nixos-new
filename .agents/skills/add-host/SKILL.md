---
name: add-host
description: Register a new machine as a host in this flake (hosts/<name>/ directory + flake.nix entry). Use whenever the user says "add a host" / "add a machine", mentions bringing a new NixOS install under this flake, or works on hardware bring-up for a specific machine.
---

# Add a host

One directory + one flake line; `lib/mkHost.nix` assembles (variant of an
existing machine → override module + `extraModules`, e.g. `desktop-lite`).

1. **`hosts/<name>/default.nix`** — one `cfg = {...}` tree: identity, locale,
   `nh.flakeDir`, git identity, feature switches. No logic. Copy the shape
   from `hosts/desktop/default.nix`. `cfg.user.name` / `cfg.repo.remote` are
   fleet defaults in `hosts/common.nix` (`mkDefault`, overridable per host);
   `nixos-copy-repo` reads them via `nix eval`.
2. **`hosts/<name>/hardware-configuration.nix`** — real `nixos-generate-config`
   output; never hand-write. Unreachable machine → minimal valid placeholder
   + TODO item.
3. **Register**: `nixosConfigurations.<name> = mkHost { hostname = "<name>"; };`
   in `flake.nix`.
4. Foreign-arch: `boot.binfmt.emulatedSystems` in the host file, no toggle.
   Non-standard platform (WSL-like): platform module input, skip loader,
   leave irrelevant switches off.
5. **Locked-account guard**: fresh host must set `cfg.user.initialPassword`
   (or root SSH key) before first switch — otherwise sudo/console login fail.
   Flag if missing.
6. Docs: README host table + flake `description`; use `sync-docs`.
7. Validate: `nix-validate` skill.
