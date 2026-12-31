---
name: nix-validate
description: Verification protocol for this NixOS flake. Use after writing or editing any .nix file, before claiming that anything builds/evaluates/works, and when the user asks to "validate", "check", "verify" or "test" the flake or config. Prevents false build claims and pins option names to nixpkgs 26.05.
---

# Validate Nix config

Never claim a build/eval/fmt ran unless you actually ran it. State exactly
which commands ran; anything not run stays unticked in PLAN.md / listed in TODO.md.

## Self-review (after editing any `.nix`)

1. Import paths resolve from each file's directory (`../../lib/importNixFiles.nix`
   from the module-tree defaults, `../modules/nixos`, `../hosts/<hostname>` from mkHost).
2. Option names verified against **pinned** 26.05 — strongest first: raw branch
   sources (`NixOS/nixpkgs@nixos-26.05`, `home-manager@release-26.05`; target small
   files), search.nixos.org (26.05 filter), grep store sources. mynixos tracks
   current — package existence only. Lix settings: docs.lix.systems.
3. Namespace: custom options under `cfg.*`; home modules option-less, gating on
   `osConfig.cfg.*`; home options declared in `home-options.nix`.
4. Single-writer: grep the attrpath across modules (auto-importer activates
   every file; a second writer conflicts or silently overrides) — esp. in
   feature folders like `hyprland/`.
5. No feature file named `default.nix`/`hardware-configuration.nix`.
6. Style: `nix fmt` is the authority; don't hand-chase it.

## Must actually run

| Purpose | Command |
|---|---|
| evaluate everything | `nix flake check` |
| formatting | `nix fmt` |
| smoke-test in QEMU | `nixos-rebuild build-vm --flake .#desktop` |
| per-host rollout | `nh os switch --dry` → `nh os test` → `nh os switch` |

`flake.lock` conflicts: regenerate (`nix flake update` / `--update-input`), never hand-edit.
