extends CharacterBody3D
class_name LastExitVehicle

signal driving_changed(active: bool)

@export var acceleration := 12.0
@export var max_speed := 18.0
@export var reverse_speed := 7.0
@export var steering_rate := 1.35

var player: LastExitPlayer
var driving := false
var speed := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var vehicle_camera: Camera3D
var transitioning := false
var driver_layer: int
var driver_mask: int
var driver_scale: Vector3
var steering_wheel: MeshInstance3D

func _ready() -> void:
	for pair in [["drive_forward", KEY_UP], ["drive_back", KEY_DOWN], ["drive_left", KEY_LEFT], ["drive_right", KEY_RIGHT]]:
		if not InputMap.has_action(pair[0]):
			InputMap.add_action(pair[0])
		var key_event := InputEventKey.new()
		key_event.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], key_event)
	_build_vehicle()
	LastExitModelLibrary.new().attach_actor_model(self, "res://assets/models/vehicles/rescue_pickup.glb", 1.0, Vector3.ZERO)

func _build_vehicle() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.15, 1.35, 4.1)
	collision.shape = shape
	collision.position.y = 0.82
	add_child(collision)

	_add_part(Vector3(0, 0.82, 0), Vector3(2.15, 0.65, 4.1), Color(0.72, 0.22, 0.12))
	_add_part(Vector3(0, 1.38, -0.25), Vector3(1.75, 0.72, 2.0), Color(0.12, 0.22, 0.27))
	_add_part(Vector3(0, 0.42, -2.08), Vector3(1.85, 0.25, 0.12), Color(0.92, 0.82, 0.55))
	_add_part(Vector3(0, 0.42, 2.08), Vector3(1.85, 0.25, 0.12), Color(0.18, 0.05, 0.04))
	for x in [-1.08, 1.08]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.42
			wheel_mesh.bottom_radius = 0.42
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.43, z)
			var wheel_mat := StandardMaterial3D.new()
			wheel_mat.albedo_color = Color(0.045, 0.045, 0.05)
			wheel.material_override = wheel_mat
			add_child(wheel)
	vehicle_camera = Camera3D.new()
	vehicle_camera.position = Vector3(0, 3.2, 7.5)
	vehicle_camera.rotation_degrees.x = -13
	vehicle_camera.current = false
	add_child(vehicle_camera)

func _add_part(part_position: Vector3, part_size: Vector3, part_color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = part_size
	mesh_instance.mesh = box
	mesh_instance.position = part_position
	var material := StandardMaterial3D.new()
	material.albedo_color = part_color
	material.metallic = 0.12
	material.roughness = 0.55
	mesh_instance.material_override = material
	add_child(mesh_instance)

func _process(_delta: float) -> void:
	if player == null:
		return
	if transitioning:
		_pose_driver(_delta, 0.0)
		return
	if Input.is_action_just_pressed("interact"):
		if driving:
			_exit_vehicle()
		elif global_position.distance_to(player.global_position) < 4.5:
			_enter_vehicle()

func _enter_vehicle() -> void:
	transitioning = true
	speed = 0.0
	player.visible = true
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	driver_layer = player.collision_layer
	driver_mask = player.collision_mask
	driver_scale = player.scale
	player.collision_layer = 0
	player.collision_mask = 0
	player.mobile_move = Vector2.ZERO
	player.velocity = Vector3.ZERO
	player._play_actor_animation("seated")
	var approach := to_global(Vector3(-1.35, 0.1, -0.25))
	var seat := to_global(Vector3(-0.43, 0.72, 0.1))
	var tween := create_tween()
	tween.tween_property(player, "global_position", approach, 0.3)
	tween.tween_property(player, "global_rotation", global_rotation, 0.2)
	tween.tween_property(player, "global_position", seat, 0.45)
	tween.parallel().tween_property(player, "scale", driver_scale * 0.72, 0.45)
	await tween.finished
	driving = true
	transitioning = false
	player.camera.current = false
	vehicle_camera.current = true
	driving_changed.emit(true)

func _exit_vehicle() -> void:
	transitioning = true
	driving = false
	speed = 0.0
	vehicle_camera.current = false
	var tween := create_tween()
	tween.tween_property(player, "global_position", to_global(Vector3(-2.5, 0.15, 0)), 0.45)
	tween.parallel().tween_property(player, "scale", driver_scale, 0.45)
	await tween.finished
	player.collision_layer = driver_layer
	player.collision_mask = driver_mask
	player._play_actor_animation("idle")
	transitioning = false
	player.velocity = Vector3.ZERO
	player.visible = true
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	player.camera.current = true
	driving_changed.emit(false)

func _physics_process(delta: float) -> void:
	if not driving:
		return
	var throttle := Input.get_action_strength("drive_forward")
	var reverse := Input.get_action_strength("drive_back")
	if throttle > 0.0:
		speed = move_toward(speed, max_speed, acceleration * throttle * delta)
	elif reverse > 0.0:
		speed = move_toward(speed, -reverse_speed, acceleration * reverse * delta)
	else:
		speed = move_toward(speed, 0.0, acceleration * 0.55 * delta)
	var steering := Input.get_action_strength("drive_right") - Input.get_action_strength("drive_left")
	if abs(speed) > 0.5:
		rotate_y(-steering * steering_rate * delta * sign(speed))
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.15
	move_and_slide()
	player.global_position = to_global(Vector3(-0.43, 0.72, 0.1))
	player.global_rotation = global_rotation
	_pose_driver(delta, steering)

func _pose_driver(delta: float, steering: float) -> void:
	var blend := 1.0 - exp(-10.0 * delta)
	player._pose_arm("LeftArm", 1.05, -0.95 + steering * 0.22, blend)
	player._pose_arm("RightArm", -1.05, -0.95 - steering * 0.22, blend)
	player._pose_bone("LeftForeArm", Vector3.RIGHT, -0.85, blend)
	player._pose_bone("RightForeArm", Vector3.RIGHT, -0.85, blend)
	player._pose_bone("LeftUpLeg", Vector3.RIGHT, -1.35, blend)
	player._pose_bone("RightUpLeg", Vector3.RIGHT, -1.35, blend)
	player._pose_bone("LeftLeg", Vector3.RIGHT, 1.45, blend)
	player._pose_bone("RightLeg", Vector3.RIGHT, 1.45, blend)
