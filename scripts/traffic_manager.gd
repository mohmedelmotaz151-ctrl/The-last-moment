extends Node3D
class_name LastExitTrafficManager

# Lightweight ambient traffic with simple signals and spacing control.
# Decorative agents intentionally avoid physics bodies for mobile performance.

var vehicles: Array[Dictionary] = []
var walkers: Array[Dictionary] = []
var signals: Array[Dictionary] = []
var traffic_enabled := true
var signal_clock := 0.0

const CAR_ROUTE := [
	Vector3(-56, 0.12, -56), Vector3(0, 0.12, -56),
	Vector3(56, 0.12, -56), Vector3(56, 0.12, 0),
	Vector3(56, 0.12, 56), Vector3(0, 0.12, 56),
	Vector3(-56, 0.12, 56), Vector3(-56, 0.12, 0)
]
const WALK_ROUTE_A := [
	Vector3(-50, 0.05, -51), Vector3(-25, 0.05, -51),
	Vector3(0, 0.05, -51), Vector3(25, 0.05, -51),
	Vector3(50, 0.05, -51)
]
const WALK_ROUTE_B := [
	Vector3(51, 0.05, -48), Vector3(51, 0.05, -24),
	Vector3(51, 0.05, 0), Vector3(51, 0.05, 24),
	Vector3(51, 0.05, 48)
]

func _ready() -> void:
	_spawn_signals()
	_spawn_traffic()
	_spawn_pedestrians()
	_update_signals()

func _process(delta: float) -> void:
	if not traffic_enabled:
		return
	signal_clock += delta
	_update_signals()
	for agent in vehicles:
		_advance_vehicle(agent, delta)
	for agent in walkers:
		_advance_walker(agent, delta)

func _spawn_signals() -> void:
	for i in range(CAR_ROUTE.size()):
		var signal_root := Node3D.new()
		signal_root.name = "TrafficSignal_%d" % i
		signal_root.position = CAR_ROUTE[i] + Vector3(4.0, 0.0, 4.0)
		_box(signal_root, "SignalPole", Vector3(0, 2.0, 0), Vector3(0.16, 4.0, 0.16), Color(0.16, 0.17, 0.18))
		_box(signal_root, "SignalHead", Vector3(0, 3.65, 0), Vector3(0.62, 1.55, 0.42), Color(0.07, 0.08, 0.09))
		var red_lamp := _sphere(signal_root, "RedLamp", Vector3(0, 4.12, 0.24), Color(0.9, 0.08, 0.06))
		var yellow_lamp := _sphere(signal_root, "YellowLamp", Vector3(0, 3.65, 0.24), Color(0.95, 0.65, 0.08))
		var green_lamp := _sphere(signal_root, "GreenLamp", Vector3(0, 3.18, 0.24), Color(0.08, 0.8, 0.22))
		add_child(signal_root)
		signals.append({
			"red": red_lamp,
			"yellow": yellow_lamp,
			"green": green_lamp,
			"state": "red"
		})

func _update_signals() -> void:
	for i in range(signals.size()):
		var phase := fposmod(signal_clock + float(i) * 2.4, 13.5)
		var state := "green" if phase < 6.0 else ("yellow" if phase < 7.5 else "red")
		var signal_data: Dictionary = signals[i]
		signal_data["state"] = state
		_set_lamp(signal_data["red"], state == "red", Color(0.95, 0.04, 0.025))
		_set_lamp(signal_data["yellow"], state == "yellow", Color(1.0, 0.58, 0.025))
		_set_lamp(signal_data["green"], state == "green", Color(0.025, 0.9, 0.12))

func _set_lamp(lamp: MeshInstance3D, active: bool, lamp_color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = lamp_color if active else lamp_color * 0.16
	material.emission_enabled = active
	material.emission = lamp_color * 0.8 if active else Color.BLACK
	lamp.material_override = material

func _sphere(parent: Node3D, node_name: String, position_value: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.19
	mesh.height = 0.38
	instance.mesh = mesh
	instance.position = position_value
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance

func _spawn_traffic() -> void:
	var car_colors := [
		Color(0.72, 0.2, 0.14), Color(0.18, 0.32, 0.42),
		Color(0.76, 0.68, 0.48), Color(0.22, 0.25, 0.23),
		Color(0.7, 0.7, 0.65), Color(0.48, 0.3, 0.18)
	]
	for i in range(6):
		var car := _make_car("AmbientCar_%d" % i, car_colors[i])
		LastExitModelLibrary.new().attach_actor_model(car, "res://assets/models/vehicles/traffic_car.glb", 1.0, Vector3.ZERO)
		add_child(car)
		var start_index := (i * 2) % CAR_ROUTE.size()
		car.position = CAR_ROUTE[start_index] + Vector3(0, 0, float(i % 2) * 2.2)
		vehicles.append({
			"node": car,
			"route": CAR_ROUTE,
			"target": (start_index + 1) % CAR_ROUTE.size(),
			"speed": 5.0 + float(i % 3) * 0.45
		})

func _make_car(car_name: String, body_color: Color) -> Node3D:
	var car := Node3D.new()
	car.name = car_name
	_box(car, "CarBody", Vector3(0, 0.62, 0), Vector3(2.0, 0.78, 4.0), body_color)
	_box(car, "CarCabin", Vector3(0, 1.2, -0.15), Vector3(1.65, 0.72, 2.0), Color(0.19, 0.28, 0.32))
	_box(car, "FrontGlass", Vector3(0, 1.23, 0.91), Vector3(1.48, 0.48, 0.06), Color(0.34, 0.48, 0.53))
	_box(car, "RearGlass", Vector3(0, 1.23, -1.2), Vector3(1.48, 0.48, 0.06), Color(0.34, 0.48, 0.53))
	for side in [-1.0, 1.0]:
		for axle_z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel"
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.38
			mesh.bottom_radius = 0.38
			mesh.height = 0.2
			wheel.mesh = mesh
			wheel.position = Vector3(side * 1.02, 0.38, axle_z)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = _material(Color(0.08, 0.08, 0.08))
			car.add_child(wheel)
	_box(car, "LeftHeadlight", Vector3(-0.66, 0.68, 2.02), Vector3(0.35, 0.2, 0.08), Color(0.98, 0.86, 0.56))
	_box(car, "RightHeadlight", Vector3(0.66, 0.68, 2.02), Vector3(0.35, 0.2, 0.08), Color(0.98, 0.86, 0.56))
	return car

func _advance_vehicle(agent: Dictionary, delta: float) -> void:
	var node: Node3D = agent["node"]
	var route: Array = agent["route"]
	var target_index: int = agent["target"]
	var target: Vector3 = route[target_index]
	var flat_target := Vector3(target.x, node.position.y, target.z)
	var offset := flat_target - node.position
	var distance := offset.length()
	if distance < 1.0:
		agent["target"] = (target_index + 1) % route.size()
		return
	var direction := offset.normalized()
	var allowed_speed := float(agent["speed"])

	# Keep a safe following gap from another ambient vehicle travelling ahead.
	for other_agent in vehicles:
		if other_agent["node"] == node:
			continue
		var other_node: Node3D = other_agent["node"]
		var separation := other_node.position - node.position
		var forward_gap := separation.dot(direction)
		var side_gap := absf(separation.dot(Vector3(-direction.z, 0, direction.x)))
		if forward_gap > 0.0 and forward_gap < 10.0 and side_gap < 2.8:
			if forward_gap < 5.0:
				allowed_speed = 0.0
			else:
				allowed_speed = minf(allowed_speed, float(agent["speed"]) * (forward_gap - 5.0) / 5.0)

	# Each route waypoint has a signal. Cars wait before entering the junction.
	var signal_state: String = signals[target_index]["state"]
	if signal_state != "green" and distance < 8.0:
		allowed_speed = 0.0
	elif distance < 11.0:
		allowed_speed = minf(allowed_speed, float(agent["speed"]) * clampf((distance - 8.0) / 3.0, 0.0, 1.0))

	node.position += direction * allowed_speed * delta
	node.look_at(node.position - direction, Vector3.UP)

func _spawn_pedestrians() -> void:
	var clothing := [Color(0.48, 0.28, 0.18), Color(0.2, 0.34, 0.28), Color(0.58, 0.48, 0.34), Color(0.25, 0.29, 0.42)]
	for i in range(8):
		var route: Array = WALK_ROUTE_A if i % 2 == 0 else WALK_ROUTE_B
		var person := _make_pedestrian("Pedestrian_%d" % i, clothing[i % clothing.size()])
		LastExitModelLibrary.new().attach_actor_model(person, "res://assets/models/characters/civilian.glb", 1.0, Vector3.ZERO)
		add_child(person)
		var start_index := (i * 2) % route.size()
		person.position = route[start_index] + Vector3(0, 0, float(i % 3) * 0.75)
		walkers.append({
			"node": person,
			"route": route,
			"target": (start_index + 1) % route.size(),
			"speed": 1.0 + float(i % 3) * 0.18
		})

func _make_pedestrian(person_name: String, clothing_color: Color) -> Node3D:
	var person := Node3D.new()
	person.name = person_name
	_box(person, "Body", Vector3(0, 0.95, 0), Vector3(0.48, 0.95, 0.3), clothing_color)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head.mesh = head_mesh
	head.position = Vector3(0, 1.62, 0)
	head.material_override = _material(Color(0.42, 0.27, 0.19))
	person.add_child(head)
	return person

func _advance_walker(agent: Dictionary, delta: float) -> void:
	var node: Node3D = agent["node"]
	var route: Array = agent["route"]
	var target_index: int = agent["target"]
	var target: Vector3 = route[target_index]
	var flat_target := Vector3(target.x, node.position.y, target.z)
	var offset := flat_target - node.position
	if offset.length() < 1.0:
		agent["target"] = (target_index + 1) % route.size()
		return
	var direction := offset.normalized()
	node.position += direction * float(agent["speed"]) * delta
	node.look_at(node.position - direction, Vector3.UP)
	node.position.y = 0.05 + absf(sin(Time.get_ticks_msec() * 0.008 + float(node.get_instance_id() % 10))) * 0.035

func set_traffic_enabled(enabled: bool) -> void:
	traffic_enabled = enabled
	for agent in vehicles + walkers:
		var node: Node3D = agent["node"]
		node.visible = enabled
	for signal_data in signals:
		var signal_root: Node3D = signal_data["red"].get_parent()
		signal_root.visible = enabled

func _box(parent: Node3D, node_name: String, position_value: Vector3, size_value: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size_value
	instance.mesh = mesh
	instance.position = position_value
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
