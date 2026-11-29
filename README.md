# Santa's Workshop

A winter incremental game for Roblox, built with [Rojo](https://rojo.space). All in-game text is English.

Make toys at the workbenches, fill your gift sack, deliver it at Santa's sleigh for coins, hire elves on toy
lines (Teddy Bears, Toy Trains, Game Consoles, Rockets, Snow Globes), buy upgrades, and start a New Christmas
(rebirth) for a permanent coin multiplier. A countdown to Christmas Eve runs on the HUD.

## Setup

Tools are managed by [Rokit](https://github.com/rojo-rbx/rokit):

```bash
rokit install
rojo build -o "roblox.rbxlx"   # build the place once, open it in Studio
rojo serve                     # then live-sync with the Rojo Studio plugin
```

To test saving in Studio, turn on *Game Settings → Security → Enable Studio Access to API Services*
(without it the game runs but does not save).

## Icons

The icons are PNGs from the FOLK Icon Pack in `assets/icons/`. They need Roblox ids, which
[Asphalt](https://github.com/jackTabsCode/asphalt) creates as `src/shared/AssetIds.luau`:

```bash
asphalt sync studio   # quick local test in Studio, no key needed (only works on this PC)
asphalt sync          # real upload: set creator.id in asphalt.toml and ASPHALT_API_KEY (Open Cloud key, Assets read + write)
```

Commit `src/shared/AssetIds.luau` and `asphalt.lock.toml` after a real upload. Until then the menus show the
Folk kit's placeholder icons. Only the Ranks and Keyboard Keys folders of the pack come with a licence (CC0);
check the others before releasing the game.

## Layout

- `src/server`: `GameService` (economy, all checks), `DataService` (DataStore saves), `MapHooks` (workbenches,
  sleigh, leaderboard board), `VoxelModels`
- `src/client`: `Hud` (countdown, coins, sack, MAKE TOYS / DELIVER, E / F keys), `Menus` (Toys, Upgrades, Rebirth),
  `ElfStations` (your hired elves working at the toy stations), `VoxelAnimations`
- `src/shared`: `GameConfig` (every number in the game), `FolkStudUI` (menu kit), `Icons`, `Format`, `Christmas`,
  `Voxel/` + `Models/` (stud-voxel models and their animations)
- `assets/map/Workshop.rbxm`: the map, built by `lune run build-map` from `.lune/`
- `art/models/`: sources of the voxel models (see `.claude/skills/lihfolk-stud-voxel`)

## Tools

- `lune run tools/sim-balance.luau`: simulates a player to check pacing (time to the first rebirth)
- `lune run tools/ui-preview/build.luau /tmp/ui.json` then `python tools/ui_preview.py /tmp/ui.json /tmp/ui`:
  renders the HUD and menus to PNG without Studio (approximate)

## Agent skills

`.claude/skills/` holds `folk-stud-ui` (menu style), `lihfolk-stud-voxel` (voxel models in headless Blender;
on Linux/macOS use `scripts/run.sh`, Blender 4.4+) and `make-map` (map-making guide and kit).
