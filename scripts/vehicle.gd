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
var steering_wheel: Node3D
var driver_door: Node3D
var seat_blend := 0.0
var steering_visual := 0.0
var wheel_pivots: Array[Node3D] = []
var wheel_meshes: Array[MeshInstance3D] = []
var wheel_roll := 0.0
var engine_audio: AudioStreamPlayer3D
var brake_audio: AudioStreamPlayer3D
var engine_phase := 0.0
var brake_lights: Array[MeshInstance3D] = []

func _ready() -> void:
	for pair in [["drive_forward", KEY_UP], ["drive_back", KEY_DOWN], ["drive_left", KEY_LEFT], ["drive_right", KEY_RIGHT]]:
		if not InputMap.has_action(pair[0]):
			InputMap.add_action(pair[0])
		var key_event := InputEventKey.new()
		key_event.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], key_event)
	_build_vehicle()
	# Use an articulated procedural cabin until a rigged vehicle model is available.
	_build_driver_details()
	_build_vehicle_effects()

func _build_vehicle() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.15, 1.35, 4.1)
	collision.shape = shape
	collision.position.y = 0.82
	add_child(collision)

	_add_part(Vector3(0, 0.82, 0), Vector3(2.15, 0.65, 4.1), Color(0.72, 0.22, 0.12))
	_add_part(Vector3(0, 1.95, -0.25), Vector3(1.8, 0.12, 1.9), Color(0.72, 0.22, 0.12))
	_add_part(Vector3(0, 1.4, -1.05), Vector3(1.75, 0.65, 0.12), Color(0.12, 0.22, 0.27))
	_add_part(Vector3(0.87, 1.4, -0.25), Vector3(0.1, 0.65, 1.6), Color(0.12, 0.22, 0.27))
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
			var pivot := Node3D.new()
			pivot.position = Vector3(x, 0.43, z)
			add_child(pivot)
			wheel_pivots.append(pivot)
			wheel_meshes.append(wheel)
			var wheel_mat := StandardMaterial3D.new()
			wheel_mat.albedo_color = Color(0.045, 0.045, 0.05)
			wheel.material_override = wheel_mat
			pivot.add_child(wheel)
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
	seat_blend = 0.0
	tween.tween_property(player, "global_position", approach, 0.3)
	tween.tween_property(driver_door, "rotation:y", -1.1, 0.35)
	tween.tween_property(player, "global_rotation", global_rotation, 0.2)
	tween.tween_property(player, "global_position", seat, 0.45)
	tween.parallel().tween_property(player, "scale", driver_scale * 0.72, 0.45)
	tween.parallel().tween_property(self, "seat_blend", 1.0, 0.45)
	tween.tween_property(driver_door, "rotation:y", 0.0, 0.3)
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
	var tween := create_tween()
	tween.tween_property(driver_door, "rotation:y", -1.1, 0.3)
	tween.tween_property(player, "global_position", to_global(Vector3(-2.5, 0.15, 0)), 0.45)
	tween.parallel().tween_property(player, "scale", driver_scale, 0.45)
	tween.parallel().tween_property(self, "seat_blend", 0.0, 0.45)
	tween.tween_property(driver_door, "rotation:y", 0.0, 0.3)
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
		_update_vehicle_effects(delta, 0.0, false)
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
	_update_vehicle_effects(delta, steering, (speed > 0.5 and reverse > 0.0) or (speed < -0.5 and throttle > 0.0))

func _pose_driver(delta: float, steering: float) -> void:
	var blend := 1.0 - exp(-10.0 * delta)
	steering_visual = lerpf(steering_visual, steering, blend)
	steering_wheel.rotation.z = -steering_visual * 1.2
	steering = steering_visual
	player._pose_arm("LeftArm", 1.15 - seat_blend * 0.1, (-0.95 + steering * 0.22) * seat_blend, blend)
	player._pose_arm("RightArm", -1.15 + seat_blend * 0.1, (-0.95 - steering * 0.22) * seat_blend, blend)
	player._pose_bone("LeftForeArm", Vector3.RIGHT, -0.85 * seat_blend, blend)
	player._pose_bone("RightForeArm", Vector3.RIGHT, -0.85 * seat_blend, blend)
	player._pose_bone("LeftUpLeg", Vector3.RIGHT, -1.35 * seat_blend, blend)
	player._pose_bone("RightUpLeg", Vector3.RIGHT, -1.35 * seat_blend, blend)
	player._pose_bone("LeftLeg", Vector3.RIGHT, 1.45 * seat_blend, blend)
	player._pose_bone("RightLeg", Vector3.RIGHT, 1.45 * seat_blend, blend)

func _build_driver_details() -> void:
	driver_door = Node3D.new()
	driver_door.position = Vector3(-0.9, 1.12, -1.0)
	add_child(driver_door)
	var door := MeshInstance3D.new()
	var panel := BoxMesh.new()
	panel.size = Vector3(0.1, 0.48, 1.35)
	door.mesh = panel
	door.position = Vector3(0, 0.12, 0.675)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.72, 0.22, 0.12)
	door.material_override = paint
	driver_door.add_child(door)
	steering_wheel = Node3D.new()
	steering_wheel.position = Vector3(-0.43, 1.48, -0.72)
	add_child(steering_wheel)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.14
	torus.outer_radius = 0.19
	ring.mesh = torus
	ring.rotation.x = PI / 2.0
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.06, 0.06, 0.07)
	ring.material_override = rubber
	steering_wheel.add_child(ring)
	for angle in [0.0, TAU / 3.0, TAU * 2.0 / 3.0]:
		var spoke := MeshInstance3D.new()
		var bar := BoxMesh.new()
		bar.size = Vector3(0.025, 0.16, 0.025)
		spoke.mesh = bar
		spoke.rotation.z = angle
		spoke.position = Vector3(-sin(angle), cos(angle), 0) * 0.08
		spoke.material_override = rubber
		steering_wheel.add_child(spoke)

func _build_vehicle_effects() -> void:
	for x in [-0.72, 0.72]:
		var light := SpotLight3D.new()
		light.position = Vector3(x, 0.9, -2.12)
		light.light_color = Color(1.0, 0.94, 0.78)
		light.light_energy = 2.2
		light.spot_range = 28.0
		light.spot_angle = 32.0
		add_child(light)
		var lamp := MeshInstance3D.new()
		var lens := BoxMesh.new()
		lens.size = Vector3(0.35, 0.18, 0.08)
		lamp.mesh = lens
		lamp.position = Vector3(x, 0.85, 2.09)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.65, 0.03, 0.02)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.02, 0.01)
		mat.emission_energy_multiplier = 0.2
		lamp.material_override = mat
		add_child(lamp)
		brake_lights.append(lamp)
	engine_audio = AudioStreamPlayer3D.new()
	engine_audio.stream = _make_vehicle_sound(false)
	engine_audio.volume_db = -19.0
	add_child(engine_audio)
	brake_audio = AudioStreamPlayer3D.new()
	brake_audio.stream = _make_vehicle_sound(true)
	brake_audio.volume_db = -23.0
	add_child(brake_audio)

func _make_vehicle_sound(brake: bool) -> AudioStreamWAV:
	var rate := 22050
	var samples := PackedByteArray()
	samples.resize(rate * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for i in rate:
		var t := float(i) / rate
		var wave := sin(TAU * 55.0 * t) * 0.45 + sin(TAU * 110.0 * t) * 0.22 + sin(TAU * 165.0 * t) * 0.1
		if brake:
			wave = sin(TAU * 680.0 * t) * 0.18 + rng.randf_range(-0.2, 0.2)
		samples.encode_s16(i * 2, int(wave * 24000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = samples
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = rate
	return stream

func _update_vehicle_effects(delta: float, steering: float, braking: bool) -> void:
	wheel_roll = fposmod(wheel_roll - speed * delta / 0.42, TAU)
	for i in wheel_pivots.size():
		var pivot := wheel_pivots[i]
		var wheel := wheel_meshes[i]
		var target := -steering * 0.48 if pivot.position.z < 0.0 else 0.0
		pivot.rotation.y = lerpf(pivot.rotation.y, target, minf(delta * 10.0, 1.0))
		wheel.rotation = Vector3(wheel_roll, 0.0, PI / 2.0)
	for lamp in brake_lights:
		var mat := lamp.material_override as StandardMaterial3D
		mat.emission_energy_multiplier = 3.0 if braking else 0.2
	if driving:
		if not engine_audio.playing:
			engine_audio.play()
		engine_audio.pitch_scale = lerpf(engine_audio.pitch_scale, 0.8 + absf(speed) / max_speed * 1.2, minf(delta * 5.0, 1.0))
	elif engine_audio.playing:
		engine_audio.stop()
	if braking and driving:
		if not brake_audio.playing:
			brake_audio.play()
	elif brake_audio.playing:
		brake_audio.stop()
