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
