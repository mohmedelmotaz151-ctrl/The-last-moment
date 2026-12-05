extends Node
class_name LastExitModelLibrary

# Optional GLB replacements for the existing Sudanese landmark placeholders.
# Missing files are intentionally ignored so the current game remains playable.
const LANDMARK_MODELS: Array[Dictionary] = [
	{
		"site": "AlFatehTowerSite",
		"path": "res://assets/models/landmarks/al_fateh_tower.glb",
		"scale": 1.0,
		"rotation_y": 0.0
	},
	{
		"site": "TutiIslandAndNile",
		"path": "res://assets/models/landmarks/tuti_island_nile.glb",
		"scale": 1.0,
		"rotation_y": 0.0
	},
	{
		"site": "BlueNileBridge",
		"path": "res://assets/models/landmarks/blue_nile_bridge.glb",
		"scale": 1.0,
		"rotation_y": 0.0
	},
	{
		"site": "OmdurmanSouq",
		"path": "res://assets/models/landmarks/omdurman_market.glb",
		"scale": 1.0,
		"rotation_y": 0.0
	}
]

func apply_to_world(world: Node3D) -> void:
	var landmarks_root := world.get_node_or_null("SudanLandmarks")
	if landmarks_root == null:
		push_warning("LAST EXIT: SudanLandmarks node was not found; imported models were skipped.")
		return

	for entry in LANDMARK_MODELS:
		_apply_landmark(landmarks_root, entry)


func _apply_landmark(landmarks_root: Node, entry: Dictionary) -> void:
	var site_name := String(entry.get("site", ""))
	var model_path := String(entry.get("path", ""))
	var site := landmarks_root.get_node_or_null(site_name) as Node3D
	if site == null:
		push_warning("LAST EXIT: Landmark site not found: " + site_name)
		return
	if not ResourceLoader.exists(model_path):
		return

	var packed_model := load(model_path) as PackedScene
	if packed_model == null:
		push_warning("LAST EXIT: Model is not a valid Godot scene: " + model_path)
		return

	_set_mesh_visibility(site, false)
	var imported_model := packed_model.instantiate() as Node3D
	if imported_model == null:
		push_warning("LAST EXIT: Imported model root must be Node3D: " + model_path)
		_set_mesh_visibility(site, true)
		return

	imported_model.name = "ImportedSketchfabModel"
	imported_model.position = Vector3.ZERO
	imported_model.rotation_degrees.y = float(entry.get("rotation_y", 0.0))
	var uniform_scale := float(entry.get("scale", 1.0))
	imported_model.scale = Vector3.ONE * uniform_scale
	site.add_child(imported_model)


func _set_mesh_visibility(root: Node, visible_value: bool) -> void:
	for child in root.get_children():
		if child is GeometryInstance3D:
			child.visible = visible_value
		_set_mesh_visibility(child, visible_value)
