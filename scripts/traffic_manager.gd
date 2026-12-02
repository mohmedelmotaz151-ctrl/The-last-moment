extends Node3D
class_name LastExitTrafficManager

# Lightweight ambient traffic and pedestrian loops for the prototype city.
# Agents are decorative and deliberately use no physics bodies.

var vehicles: Array[Dictionary] = []
var walkers: Array[Dictionary] = []
var traffic_enabled := true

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
	_spawn_traffic()
	_spawn_pedestrians()

func _process(delta: float) -> void:
	if not traffic_enabled:
		return
	for agent in vehicles:
		_advance_agent(agent, delta)
	for agent in walkers:
		_advance_agent(agent, delta)

func _spawn_traffic() -> void:
	var car_colors := [
		Color(0.72, 0.2, 0.14), Color(0.18, 0.32, 0.42),
		Color(0.76, 0.68, 0.48), Color(0.22, 0.25, 0.23),
		Color(0.7, 0.7, 0.65), Color(0.48, 0.3, 0.18)
	]
	for i in range(6):
		var car := _make_car("AmbientCar_%d" % i, car_colors[i])
		add_child(car)
		var start_index := (i * 2) % CAR_ROUTE.size()
		var start_point: Vector3 = CAR_ROUTE[start_index]
		car.position = start_point + Vector3(0, 0, float(i % 2) * 2.2)
		vehicles.append({
			"node": car,
			"route": CAR_ROUTE,
			"target": (start_index + 1) % CAR_ROUTE.size(),
			"speed": 5.0 + float(i % 3) * 0.65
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

func _spawn_pedestrians() -> void:
	var clothing := [Color(0.48, 0.28, 0.18), Color(0.2, 0.34, 0.28), Color(0.58, 0.48, 0.34), Color(0.25, 0.29, 0.42)]
	for i in range(8):
		var route: Array = WALK_ROUTE_A if i % 2 == 0 else WALK_ROUTE_B
		var person := _make_pedestrian("Pedestrian_%d" % i, clothing[i % clothing.size()])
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

func _advance_agent(agent: Dictionary, delta: float) -> void:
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
	if direction.length() > 0.01:
		node.look_at(node.position - direction, Vector3.UP)
	if node.name.begins_with("Pedestrian"):
		node.position.y = 0.05 + absf(sin(Time.get_ticks_msec() * 0.008 + float(node.get_instance_id() % 10))) * 0.035

func set_traffic_enabled(enabled: bool) -> void:
	traffic_enabled = enabled
	for agent in vehicles + walkers:
		var node: Node3D = agent["node"]
		node.visible = enabled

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
