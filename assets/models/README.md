# LAST EXIT — Imported 3D models

This folder is the local asset location for models that will be imported into the Godot game. Keep the current procedural game assets: they remain the fallback until a valid model file is present.

## Landmark replacement slots

| Model | Expected file |
|---|---|
| Al Fateh Tower | `landmarks/al_fateh_tower.glb` |
| Tuti Island and Nile environment | `landmarks/tuti_island_nile.glb` |
| Blue Nile Bridge | `landmarks/blue_nile_bridge.glb` |
| Omdurman Market | `landmarks/omdurman_market.glb` |

The loader is in `scripts/model_library.gd` and is called by `scripts/world.gd`. If a file is missing, the original procedural landmark remains visible. When a file exists, the imported model replaces only the landmark meshes; Arabic labels and the rest of the game logic are preserved.

## Player character — selected workflow

The first player-character target is a realistic male humanoid downloaded from [Adobe Mixamo](https://www.mixamo.com/). Mixamo is free with an Adobe ID, and Adobe lists video games among the permitted royalty-free uses. Do not redistribute the raw character/animation files as a standalone asset pack; include them only as part of the finished game. See the [official Mixamo FAQ](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html).

### Required player file

Place the exported model at:

`characters/player.glb`

The exported GLB must contain one humanoid skeleton and three animation clips. Rename the clips in Blender before exporting so their names are clear:

- `Idle`
- `Walk`
- `Run`

Suggested workflow:

1. Open Mixamo and sign in with your Adobe ID.
2. Choose a realistic male character (start with **Y Bot** as the neutral prototype).
3. Download the character in a neutral/T-pose with skin.
4. Download the Idle, Walking and Running animations for the same character/skeleton.
5. Combine the character and clips in Blender, rename the actions to `Idle`, `Walk`, and `Run`, then export as glTF Binary (`.glb`).
6. Put the resulting file at `assets/models/characters/player.glb`.

The Godot player script now searches the imported model for an AnimationPlayer and maps clip names automatically (case-insensitive, accepting equivalent names such as Stand, Jog or Sprint). If the model or any required clip is missing, the existing procedural player and its fallback animations remain active.

### Import checks

- Keep the model facing the same forward direction as the current player.
- Set the feet at ground level and target a character height near 1.7–1.9 metres.
- Keep the model root at its origin; adjust the scale only after checking it in Godot.
- Ensure the three clips share the same skeleton and loop cleanly.
- Do not replace the player's CharacterBody3D, collision shape, camera, touch controls, or mission logic.

## Other gameplay actor model slots

| Actor | File path |
|---|---|
| Rescued civilian and ambient pedestrians | `characters/civilian.glb` |
| Rescue pickup | `vehicles/rescue_pickup.glb` |
| Ambient traffic car | `vehicles/traffic_car.glb` |

These are optional slots. The original procedural meshes remain visible when the corresponding file is absent. The player, rescue, movement, collision, camera and traffic logic remain in their existing scripts.

## Other asset libraries

- [Kenney 3D assets](https://kenney.nl/assets) — CC0 game-ready packs, useful for props and prototype vehicles.
- [Poly Haven models](https://polyhaven.com/models) — CC0 PBR environment props and nature.
- [Sketchfab downloadable models](https://sketchfab.com/search?features=downloadable&type=models) — select only downloadable models and verify the exact license for each item.

No third-party model binaries are included yet. The Mixamo player GLB must be downloaded and exported locally before it can appear in the game. Never put Sketchfab Client Secrets, OAuth tokens, or API credentials in this folder or in the Android project.
