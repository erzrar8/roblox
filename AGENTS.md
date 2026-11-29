# Instructions for AI agents

Santa's Workshop: a Roblox incremental game built with Rojo (see README.md). All in-game text is English.

- **Roblox knowledge vault:** `docs/vault/` (LihFolk Vault). For any Roblox task, grep `docs/vault/VAULT_INDEX.md`
  first and apply the best two or three notes (see `docs/vault/AGENTS.md`). Cite the note titles you used.
- **Skills** in `.claude/skills/`: `folk-stud-ui` (menus), `lihfolk-stud-voxel` (voxel models; Linux: `scripts/run.sh`),
  `make-map` (map style guide; the map here is built with `lune run build-map`), and the vault's `roblox-*` skills
  (datastore safety, secure remotes, anti-exploit, performance, UI, monetization, debugging, asset import,
  system builder, vault research). Use the matching skill for every change.
- **Rules:** the server owns every number (`src/server/GameService.luau`); clients only send requests and read player
  attributes. All balance numbers live in `src/shared/GameConfig.luau`.
- **Checks before committing:** `rojo build -o /tmp/test.rbxlx`, `lune run check-map`, `lune run tools/sim-balance.luau`,
  and the UI preview (`tools/ui-preview/build.luau` + `tools/ui_preview.py`) for UI changes.
