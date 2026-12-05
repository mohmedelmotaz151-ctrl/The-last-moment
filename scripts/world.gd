extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const MissionScript = preload("res://scripts/mission_manager.gd")
const HUDScript = preload("res://scripts/hud.gd")
const CivilianScript = preload("res://scripts/civilian.gd")
const RescueScript = preload("res://scripts/rescue_manager.gd")
const CinematicScript = preload("res://scripts/cinematic_manager.gd")
const MapOverlayScript = preload("res://scripts/map_overlay.gd")
const SudanLandmarksScript = preload("res://scripts/sudan_landmarks.gd")
const TrafficManagerScript = preload("res://scripts/traffic_manager.gd")
const ModelLibraryScript = preload("res://scripts/model_library.gd")

var player: LastExitPlayer
var missions: LastExitMissionManager
var hud: LastExitHUD
var cinematic: LastExitCinematicManager
var map_overlay: LastExitMapOverlay

func _ready() -> void:
	_build_environment()
	_build_city()
	_build_street_details()
	_build_landmarks()
	var model_library = ModelLibraryScript.new()
	model_library.name = "ModelLibrary"
	add_child(model_library)
	model_library.apply_to_world(self)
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
			var seed_value: int = absi(x * 31 + z * 17)
			var height := 7.0 + float(seed_value % 5) * 2.2
			var width := 10.0 + float(seed_value % 3) * 2.0
			var color := Color(0.68, 0.56, 0.42) if seed_value % 2 == 0 else Color(0.55, 0.48, 0.39)
			var building_position := Vector3(x * 28 + 13, height / 2.0, z * 28 + 13)
			var building_size := Vector3(width, height, width)
			var building := _box("Building_%d_%d" % [x, z], building_position, building_size, color)
			add_child(building)
			_add_box_collision(building_position, building_size, "BuildingCollision")
			_build_windows(building.position, width, height)
			_add_building_details(building_position, width, height, seed_value)
			_add_rooftop_tank(building_position, width, height, seed_value)

func _build_windows(center: Vector3, width: float, height: float) -> void:
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.18, 0.27, 0.3)
	window_material.metallic = 0.25
	for floor_index in range(1, int(height / 2.4)):
		for side in [-1, 1]:
			var window := _box("Window", center + Vector3(side * (width / 2.0 + 0.03), floor_index * 2.2 - height / 2.0, 0), Vector3(0.08, 0.9, 1.0), Color(0.16, 0.24, 0.28))
			window.material_override = window_material
			add_child(window)

func _build_street_details() -> void:
	# Road markings on the main north-south and east-west avenues.
	for i in range(-8, 9):
		add_child(_box("LaneMark_NS", Vector3(0, 0.035, i * 7.0), Vector3(0.16, 0.035, 3.2), Color(0.88, 0.78, 0.55)))
		add_child(_box("LaneMark_EW", Vector3(i * 7.0, 0.04, 0), Vector3(3.2, 0.035, 0.16), Color(0.88, 0.78, 0.55)))
	for z in range(-3, 4):
		_add_street_light(Vector3(6.5, 0, z * 32.0))
		_add_palm(Vector3(-7.0, 0, z * 34.0))
		_add_palm(Vector3(8.0, 0, z * 34.0 + 10.0))
	# Crosswalks, curbs, bus shelter and street furniture make the avenues feel lived-in.
	for stripe in range(6):
		var offset := -3.0 + float(stripe) * 1.2
		add_child(_box("Crosswalk_NS", Vector3(offset, 0.055, 5.4), Vector3(0.72, 0.04, 3.2), Color(0.82, 0.8, 0.72)))
		add_child(_box("Crosswalk_EW", Vector3(5.4, 0.06, offset), Vector3(3.2, 0.04, 0.72), Color(0.82, 0.8, 0.72)))
	for side in [-1.0, 1.0]:
		add_child(_box("Sidewalk_NS", Vector3(side * 4.7, 0.08, 0), Vector3(1.2, 0.16, 250), Color(0.62, 0.56, 0.46)))
		add_child(_box("Sidewalk_EW", Vector3(0, 0.08, side * 4.7), Vector3(250, 0.16, 1.2), Color(0.62, 0.56, 0.46)))
	for z in [-42.0, 42.0]:
		_add_bus_stop(Vector3(10, 0, z))
		_add_waste_bin(Vector3(-10, 0, z + 5.0))
	# A small market frontage gives the central district a recognisable Sudanese street feel.
	_add_shop_front(Vector3(17, 0, -12), "سوق الحي")
	_add_shop_front(Vector3(-17, 0, -12), "بقالة النيل")


func _add_building_details(center: Vector3, width: float, height: float, seed_value: int) -> void:
	# Warm plaster facades, recessed-looking entrances, balconies and rooftop equipment.
	var front_z := center.z + width * 0.5 + 0.12
	_box("BuildingEntrance", Vector3(center.x, 1.15, front_z), Vector3(1.5, 2.3, 0.16), Color(0.25, 0.19, 0.14))
	for floor_index in range(1, int(height / 3.0)):
		if (floor_index + seed_value) % 2 == 0:
			var balcony_y := float(floor_index) * 2.6
			_box("BalconySlab", Vector3(center.x, balcony_y, front_z + 0.45), Vector3(width * 0.58, 0.16, 1.0), Color(0.55, 0.49, 0.4))
			_box("BalconyRail", Vector3(center.x, balcony_y + 0.48, front_z + 0.88), Vector3(width * 0.58, 0.08, 0.08), Color(0.24, 0.27, 0.27))
			for rail_index in range(5):
				var rail_x := center.x - width * 0.27 + float(rail_index) * width * 0.135
				_box("BalconyBar", Vector3(rail_x, balcony_y + 0.25, front_z + 0.88), Vector3(0.055, 0.48, 0.055), Color(0.24, 0.27, 0.27))
	for corner in [-1.0, 1.0]:
		_box("RoofParapet", center + Vector3(corner * (width * 0.5 - 0.12), height * 0.5 + 0.38, 0), Vector3(0.22, 0.75, width), Color(0.61, 0.51, 0.4))
		_box("RoofParapet", center + Vector3(0, height * 0.5 + 0.38, corner * (width * 0.5 - 0.12)), Vector3(width, 0.75, 0.22), Color(0.61, 0.51, 0.4))
	if seed_value % 2 == 0:
		_box("OutdoorACUnit", center + Vector3(width * 0.35, 1.8, width * 0.5 + 0.22), Vector3(0.85, 0.55, 0.42), Color(0.72, 0.74, 0.7))
	if seed_value % 4 == 0:
		_box("FacadeShade", center + Vector3(0, 2.7, width * 0.5 + 0.2), Vector3(width * 0.72, 0.18, 0.75), Color(0.56, 0.2, 0.14))

func _add_bus_stop(position_value: Vector3) -> void:
	_box("BusStopBench", position_value + Vector3(0, 0.55, 0), Vector3(2.8, 0.18, 0.65), Color(0.34, 0.28, 0.21))
	for x in [-1.2, 1.2]:
		_box("BusStopLeg", position_value + Vector3(x, 0.28, 0), Vector3(0.12, 0.55, 0.12), Color(0.22, 0.23, 0.22))
	_box("BusStopRoof", position_value + Vector3(0, 2.4, 0), Vector3(3.4, 0.18, 1.5), Color(0.55, 0.2, 0.15))
	for x in [-1.5, 1.5]:
		_box("BusStopPost", position_value + Vector3(x, 1.2, 0), Vector3(0.12, 2.4, 0.12), Color(0.28, 0.29, 0.28))
	var sign := Label3D.new()
	sign.text = "موقف"
	sign.position = position_value + Vector3(0, 3.0, 0)
	sign.font_size = 24
	sign.modulate = Color.WHITE
	add_child(sign)

func _add_waste_bin(position_value: Vector3) -> void:
	_box("StreetWasteBin", position_value + Vector3(0, 0.65, 0), Vector3(0.8, 1.3, 0.8), Color(0.19, 0.34, 0.28))
	_box("WasteBinLid", position_value + Vector3(0, 1.34, 0), Vector3(0.9, 0.12, 0.9), Color(0.14, 0.24, 0.2))

func _add_rooftop_tank(center: Vector3, width: float, height: float, seed_value: int) -> void:
	if seed_value % 3 != 0:
		return
	var tank := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.72
	cylinder.bottom_radius = 0.72
	cylinder.height = 1.35
	tank.mesh = cylinder
	tank.position = center + Vector3(width * 0.22, 0.75, width * 0.18)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.34, 0.42)
	material.metallic = 0.18
	tank.material_override = material
	add_child(tank)

func _add_street_light(position_value: Vector3) -> void:
	add_child(_box("StreetLightPole", position_value + Vector3(0, 3.0, 0), Vector3(0.16, 6.0, 0.16), Color(0.16, 0.17, 0.17)))
	add_child(_box("StreetLightArm", position_value + Vector3(0.65, 5.75, 0), Vector3(1.4, 0.12, 0.12), Color(0.16, 0.17, 0.17)))
	var lamp := _box("StreetLamp", position_value + Vector3(1.2, 5.65, 0), Vector3(0.45, 0.18, 0.38), Color(0.95, 0.78, 0.42))
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(0.95, 0.78, 0.42)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(0.95, 0.66, 0.3) * 0.55
	lamp.material_override = lamp_material

func _add_palm(position_value: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22
	trunk_mesh.bottom_radius = 0.38
	trunk_mesh.height = 5.0
	trunk.mesh = trunk_mesh
	trunk.position = position_value + Vector3(0, 2.5, 0)
	var trunk_material := StandardMaterial3D.new()
	trunk_material.albedo_color = Color(0.36, 0.23, 0.13)
	trunk.material_override = trunk_material
	add_child(trunk)
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		var frond := _box("PalmFrond", position_value + Vector3(cos(angle) * 1.35, 5.0, sin(angle) * 1.35), Vector3(0.35, 0.12, 2.7), Color(0.19, 0.34, 0.16))
		frond.rotation.y = -angle
		add_child(frond)

func _add_shop_front(position_value: Vector3, shop_name: String) -> void:
	add_child(_box("ShopAwning", position_value + Vector3(0, 2.8, -1.5), Vector3(6.0, 0.22, 2.0), Color(0.58, 0.18, 0.12)))
	var sign := Label3D.new()
	sign.text = shop_name
	sign.position = position_value + Vector3(0, 3.6, -2.25)
	sign.font_size = 42
	sign.modulate = Color(1.0, 0.91, 0.72)
	add_child(sign)

func _build_landmarks() -> void:
	var sudan_landmarks = SudanLandmarksScript.new()
	sudan_landmarks.name = "SudanLandmarks"
	add_child(sudan_landmarks)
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

	var traffic_manager = TrafficManagerScript.new()
	traffic_manager.name = "TrafficManager"
	add_child(traffic_manager)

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
	missions.mission_completed.connect(func(title_text: String):
		hud.show_toast("اكتملت المهمة: " + title_text)
		cinematic.show_completion(title_text)
	)
	var vehicle_script = preload("res://scripts/vehicle.gd")
	var vehicle = vehicle_script.new()
	vehicle.name = "RescuePickup"
	vehicle.position = Vector3(-22, 0.2, 13)
	vehicle.player = player
	add_child(vehicle)
	vehicle.driving_changed.connect(hud.set_driving_controls)
	hud.set_driving_controls(false)

	# Civilian rescue activity: escort each person back to the marked rescue centre.
	var civilian_nodes: Array[LastExitCivilian] = []
	var civilian_data := [
		{"name": "أحمد", "position": Vector3(-8, 0, -12)},
		{"name": "سارة", "position": Vector3(20, 0, 20)},
		{"name": "مريم", "position": Vector3(42, 0, -12)}
	]
	for data in civilian_data:
		var civilian: LastExitCivilian = CivilianScript.new()
		civilian.display_name = String(data["name"])
		civilian.position = data["position"]
		add_child(civilian)
		civilian_nodes.append(civilian)

	var rescue_manager: LastExitRescueManager = RescueScript.new()
	rescue_manager.name = "RescueManager"
	add_child(rescue_manager)
	rescue_manager.setup(player, civilian_nodes)
	rescue_manager.rescue_status_changed.connect(hud.set_rescue_status)
	rescue_manager.civilian_rescued.connect(func(person_name: String): hud.show_toast("تم إنقاذ " + person_name))

	# The map is hidden until the player taps its button; it shows landmarks, civilians and the active objective direction.
	map_overlay = MapOverlayScript.new()
	map_overlay.name = "MapOverlay"
	add_child(map_overlay)
	map_overlay.setup(player, missions, civilian_nodes)
	# Show the story introduction first; reveal the first objective after the player continues or skips it.
	cinematic = CinematicScript.new()
	cinematic.name = "CinematicManager"
	add_child(cinematic)
	cinematic.intro_finished.connect(_on_intro_finished)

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


func _on_intro_finished() -> void:
	missions.mission_changed.connect(cinematic.show_mission)
	missions._emit_state()
