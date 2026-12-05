# LAST EXIT — Imported 3D models

This folder is the local asset location for models that will be imported into the Godot game. Keep the current procedural game assets: they remain the fallback until a valid model file is present.

## Landmark replacement slots

Place licensed, downloaded GLB files at these exact paths:

| Model | Expected file |
|---|---|
| Al Fateh Tower | `landmarks/al_fateh_tower.glb` |
| Tuti Island and Nile environment | `landmarks/tuti_island_nile.glb` |
| Blue Nile Bridge | `landmarks/blue_nile_bridge.glb` |
| Omdurman Market | `landmarks/omdurman_market.glb` |

The loader is in `scripts/model_library.gd` and is called by `scripts/world.gd`. If a file is missing, the original procedural landmark remains visible. When a file exists, the imported model replaces only the landmark meshes; Arabic labels and the rest of the game logic are preserved.

## Model preparation

1. Download only models whose Sketchfab page explicitly allows downloading.
2. Check the model's license and whether it permits use in a commercial Android game.
3. Keep the creator name, model URL, license name, and download date in a small attribution note.
4. Prefer GLB/glTF, apply transforms, and place the model origin at ground level near its center.
5. Use reasonable mobile textures (typically 1K or 2K), remove unused materials, and keep polygon counts appropriate for Android.
6. Open the project in Godot 4.3+ and allow the imported resources to finish processing.

Do not put Sketchfab Client Secrets, OAuth tokens, or API credentials in this folder or in the Android project. The Viewer API is for web-based preview; the game uses local GLB resources imported by Godot.


## Gameplay actor model slots

| Actor | File path |
|---|---|
| Player character | `characters/player.glb` |
| Rescued civilian and ambient pedestrians | `characters/civilian.glb` |
| Rescue pickup | `vehicles/rescue_pickup.glb` |
| Ambient traffic car | `vehicles/traffic_car.glb` |

These are optional slots. The original procedural meshes remain visible when the corresponding file is absent. The player, rescue, movement, collision, camera and traffic logic remain in their existing scripts.

## Candidate libraries (check the individual asset page before download)

- [Kenney 3D assets](https://kenney.nl/assets) — CC0 game-ready packs, useful for props and prototype vehicles.
- [Poly Haven models](https://polyhaven.com/models) — CC0 PBR environment props and nature.
- [Sketchfab downloadable models](https://sketchfab.com/search?features=downloadable&type=models) — select only downloadable models and verify the exact license.
- [Mixamo](https://www.mixamo.com/) — character rigging and animation workflow; verify the current terms for each download.

No third-party model binaries are included yet. Each selected file must be downloaded, checked for its license, and tested in Godot before release.
