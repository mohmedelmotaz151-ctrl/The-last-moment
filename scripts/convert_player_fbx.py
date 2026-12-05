import bpy
import sys
from pathlib import Path

source, target = map(Path, sys.argv[sys.argv.index("--") + 1:])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(source.resolve()))
if not any(o.type == "ARMATURE" for o in bpy.context.scene.objects):
    raise RuntimeError("No character armature found")
print("Imported actions:", [a.name for a in bpy.data.actions])
target.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(target.resolve()), export_format="GLB", export_animations=True)
if not target.is_file():
    raise RuntimeError("GLB export failed")
