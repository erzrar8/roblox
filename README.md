# incremental

Winter incremental game for Roblox, built with [Rojo](https://rojo.space).

## Setup

Tools (Rojo, Lune) are managed by [Rokit](https://github.com/rojo-rbx/rokit):

```bash
rokit install
rojo build -o "roblox.rbxlx"   # build the place once, open it in Studio
rojo serve                     # then live-sync with the Rojo Studio plugin
```

## Layout

- `src/server` → `ServerScriptService.Server`
- `src/client` → `StarterPlayer.StarterPlayerScripts.Client`
- `src/shared` → `ReplicatedStorage.Shared`
  - `FolkStudUI` + `FolkStudConfig`: Folk Stud UI kit and its sample menu content (built at runtime by `client/FolkMenus`)
  - `Voxel/ModelBuild`, `Voxel/ModelAnimator`: build and animate voxel models
  - `Models/<Name>Data`, `Models/<Name>Clips`: models exported by the voxel pipeline

## Agent skills

`.claude/skills/` holds two skills:

- `folk-stud-ui`: the Folk Stud UI menu style.
- `lihfolk-stud-voxel`: stud-voxel models made in headless Blender. On Linux/macOS use
  `scripts/run.sh` / `scripts/run_brick.sh` (Blender 4.4+ via `BLENDER_EXE`, `blender` on PATH,
  or `scripts/install_blender.sh`). `run.sh <model.py> export <dir>` writes the `<Name>Data.luau` /
  `<Name>Clips.luau` that go in `src/shared/Models`.
