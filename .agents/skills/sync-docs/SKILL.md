---
name: sync-docs
description: Bring this repo's markdown docs back in sync after a change. Use at the end of any task that changed modules, hosts, options, phases or conventions, when the user says "update the docs" / "sync docs" / "are the docs current", or before wrapping up a session that touched Nix files. Covers PLAN.md, TODO.md, docs/ARCHITECTURE.md, docs/OPTIONS.md, AGENTS.md and README.md.
---

# Sync the docs

| File | Owns |
|---|---|
| PLAN.md | open work + decisions (landed = one line, no history prose) |
| TODO.md | only currently actionable items |
| docs/ARCHITECTURE.md | how the config fits together |
| docs/OPTIONS.md | complete `cfg.*` reference + per-host matrix |
| AGENTS.md | conventions & recipes (update only when a convention changed) |
| README.md | overview, host table, usage commands |

1. List what changed (`git status`/diff) — features, options, hosts, conventions.
2. Update only the files whose job is affected; grep the changed
   feature/option name across all six to catch stale mentions.
3. Current state only: no dated changelogs, no "this session" references —
   a fresh reader goes PLAN → AGENTS → ARCHITECTURE without session history.
