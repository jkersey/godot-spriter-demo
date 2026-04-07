# godot-spriter-demo

A Godot 4.6 demo project showcasing the full pipeline from Blender sprite rendering to in-game animation. Characters are rendered in Blender, exported via the [Spriter](https://github.com/jkersey/spriter) script, and imported into Godot using the [godot-spriter-importer](https://github.com/jkersey/godot-spriter-importer) plugin.

## Pipeline Overview

```
Blender → Spriter script → .jssn + .png → godot-spriter-importer → SpriteFrames → AnimatedSprite2D
```

1. **Blender** — Characters are modeled and rendered as sprite sheets across all required animation actions and 8 facing directions (N, NE, E, SE, S, SW, W, NW).
2. **Spriter** — A Blender Python script that automates the rendering and packages the output as a `.jssn` (JSON sprite sheet descriptor) + paired `.png` texture.
3. **godot-spriter-importer** — A Godot editor plugin (`addons/spriter/`) that recognizes `.jssn` files on import and converts them into native `SpriteFrames` resources, ready to use with `AnimatedSprite2D`.

## What This Demo Shows

- Importing `.jssn` sprite sheets and using them with `AnimatedSprite2D`
- Animation naming convention: `{action}_{direction}` (e.g., `walk_northeast`, `idle_south`, `punch_northwest`)
- An isometric tile map generated at runtime (no external tile images required)
- Player character with click-to-move pathfinding (AStarGrid2D)
- NPC with autonomous random-walk AI that detects and reacts to the player

## Controls

| Input | Action |
|---|---|
| Left-click tile | Move player to tile |
| Ctrl + Left-click | Player punches |

## Project Structure

```
godot-spriter-demo/
├── addons/spriter/          # godot-spriter-importer plugin
├── assets/sprites/          # .jssn + .png sprite sheet pairs
├── scenes/                  # Main, Player, and NPC scenes
└── scripts/                 # GDScript source
    ├── character.gd          # Base class: pathfinding, animation, movement
    ├── player.gd             # Player subclass
    ├── npc.gd                # NPC subclass with AI behavior
    └── main.gd               # Scene setup, tilemap generation, input
```

## Animation Conventions

Animations must follow the `{action}_{direction}` naming pattern. The character base class selects the correct animation automatically based on movement direction and current action state.

**Actions:** `idle`, `walk`, `punch`  
**Directions:** `north`, `northeast`, `east`, `southeast`, `south`, `southwest`, `west`, `northwest`

## Requirements

- [Godot 4.6](https://godotengine.org/)
- Sprite assets exported by the [Spriter](https://github.com/jkersey/spriter) Blender script

## Getting Started

1. Clone this repository.
2. Open the project in Godot 4.6.
3. If sprite assets show import errors, select each `.jssn` file in the FileSystem panel and click **Reimport** (the PNG must be imported first).
4. Run the project — the main scene loads automatically.

## Related Projects

- [spriter](https://github.com/jkersey/spriter) — Blender script that renders and packages sprite sheets as `.jssn` + `.png`
- [godot-spriter-importer](https://github.com/jkersey/godot-spriter-importer) — Godot editor plugin for importing `.jssn` files
