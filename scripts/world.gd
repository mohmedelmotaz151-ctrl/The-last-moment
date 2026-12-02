extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const MissionScript = preload("res://scripts/mission_manager.gd")
const HUDScript = preload("res://scripts/hud.gd")

var player: LastExitPlayer
var missions: LastExitMissionManager
var hud: LastExitHUD

func _ready() -> void:
	_build_environment()
	_build_city()
	_build_landmarks()
	_build_player_and_gameplay()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.24, 0.38)
	sky_material.sky_horizon_color = Color(0.78, 0.62, 0.43)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.15
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

	var ground := _box("DesertGround", Vector3(0, -0.6, 0), Vector3(260, 1, 260), Color(0.57, 0.43, 0.29))
	add_child(ground)
	_add_box_collision(Vector3(0, -0.6, 0), Vector3(260, 1, 260), "GroundCollision")

func _build_city() -> void:
	# A compact procedural city block layout, ready for imported Kenney/Poly Haven assets.
	for i in range(-4, 5):
		var road_x := _box("RoadX_%d" % i, Vector3(i * 28, -0.05, 0), Vector3(8, 0.12, 250), Color(0.12, 0.13, 0.14))
		add_child(road_x)
		var road_z := _box("RoadZ_%d" % i, Vector3(0, -0.04, i * 28), Vector3(250, 0.12, 8), Color(0.12, 0.13, 0.14))
		add_child(road_z)
	for x in range(-3, 4):
		for z in range(-3, 4):
			if abs(x) < 2 and abs(z) < 2:
				continue
			var seed_value := abs(x * 31 + z * 17)
			var height := 7.0 + float(seed_value % 5) * 2.2
			var width := 10.0 + float(seed_value % 3) * 2.0
			var color := Color(0.68, 0.56, 0.42) if seed_value % 2 == 0 else Color(0.55, 0.48, 0.39)
			var building_position := Vector3(x * 28 + 13, height / 2.0, z * 28 + 13)
			var building_size := Vector3(width, height, width)
			var building := _box("Building_%d_%d" % [x, z], building_position, building_size, color)
			add_child(building)
			_add_box_collision(building_position, building_size, "BuildingCollision")
			_build_windows(building.position, width, height)

func _build_windows(center: Vector3, width: float, height: float) -> void:
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.18, 0.27, 0.3)
	window_material.metallic = 0.25
	for floor_index in range(1, int(height / 2.4)):
		for side in [-1, 1]:
			var window := _box("Window", center + Vector3(side * (width / 2.0 + 0.03), floor_index * 2.2 - height / 2.0, 0), Vector3(0.08, 0.9, 1.0), Color(0.16, 0.24, 0.28))
			window.material_override = window_material
			add_child(window)

func _build_landmarks() -> void:
	_add_marker("مركز الإنقاذ", Vector3(-30, 0.1, 24), Color(0.15, 0.65, 0.36))
	_add_marker("مخزن الإمدادات", Vector3(0, 0.1, -24), Color(0.2, 0.55, 0.9))
	_add_marker("نقطة التجمع", Vector3(34, 0.1, 18), Color(0.9, 0.65, 0.18))

func _add_marker(label_text: String, position_value: Vector3, color: Color) -> void:
	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.6
	mesh.bottom_radius = 1.6
	mesh.height = 0.25
	marker.mesh = mesh
	marker.position = position_value
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color * 0.35
	marker.material_override = material
	add_child(marker)
	var label := Label3D.new()
	label.text = label_text
	label.position = position_value + Vector3(0, 2.2, 0)
	label.font_size = 40
	label.modulate = Color.WHITE
	add_child(label)

func _build_player_and_gameplay() -> void:
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(-30, 1.2, 24)
	add_child(player)

	missions = MissionScript.new()
	missions.name = "MissionManager"
	add_child(missions)
	missions.bind_player(player)
	player.set_meta("mission_manager", missions)

	hud = HUDScript.new()
	hud.name = "HUD"
	add_child(hud)
	hud.bind_player(player)
	missions.mission_changed.connect(hud.set_mission)
	missions.resources_changed.connect(hud.set_resources)
	missions.mission_completed.connect(func(title_text: String): hud.show_toast("اكتملت المهمة: " + title_text))
	missions._emit_state()

func _box(node_name: String, position_value: Vector3, size_value: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size_value
	instance.mesh = mesh
	instance.position = position_value
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	instance.material_override = material
	return instance

func _add_box_collision(position_value: Vector3, size_value: Vector3, node_name: String) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position_value
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size_value
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
