# incremental

Gra typu incremental na Robloxa, budowana z [Rojo](https://rojo.space).

## Start

Narzędzia (Rojo, Lune) instaluje [Rokit](https://github.com/rojo-rbx/rokit):

```bash
rokit install
```

Zbudowanie place'a od zera:

```bash
rojo build -o "roblox.rbxlx"
```

Otwórz `roblox.rbxlx` w Roblox Studio i uruchom serwer Rojo:

```bash
rojo serve
```

## Struktura

- `src/server` → `ServerScriptService.Server`
- `src/client` → `StarterPlayer.StarterPlayerScripts.Client`
- `src/shared` → `ReplicatedStorage.Shared`
