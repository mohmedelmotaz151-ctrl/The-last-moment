extends CharacterBody3D
class_name LastExitPlayer

@export var walk_speed := 5.0
@export var run_speed := 8.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.0025

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var mobile_move := Vector2.ZERO
var yaw := 0.0
var pitch := -0.18
var camera_pivot: Node3D
var camera: Camera3D
var touch_points: Dictionary = {}
var animation_player: AnimationPlayer
var imported_actor_model: Node3D
var imported_animation_player: AnimationPlayer
var imported_animation_names: Dictionary = {}
var rig: Skeleton3D
var motion_state := "idle"
var motion_phase := 0.0
var rig_bones: Dictionary = {}
var arm_left: Node3D
var arm_right: Node3D
var leg_left: Node3D
var leg_right: Node3D

func _ready() -> void:
	_add_action("move_forward", KEY_W)
	_add_action("move_back", KEY_S)
	_add_action("move_left", KEY_A)
	_add_action("move_right", KEY_D)
	_add_action("run", KEY_SHIFT)
	_add_action("jump", KEY_SPACE)
	_add_action("interact", KEY_E)
	_build_body()
	imported_actor_model = LastExitModelLibrary.new().attach_actor_model(
		self,
		"res://assets/models/characters/player.glb",
		1.0,
		Vector3.ZERO
	)
	_build_animations()
	_build_camera()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _add_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)

func _build_body() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var body_mesh := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.34
	mesh.height = 1.3
	body_mesh.mesh = mesh
	body_mesh.position.y = 1.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.28, 0.24)
	material.roughness = 0.92
	body_mesh.material_override = material
	add_child(body_mesh)

	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.48, 0.31, 0.22)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position.y = 1.82
	head.material_override = skin
	add_child(head)
	arm_left = _make_limb("ArmLeft", Vector3(-0.4, 1.42, 0), 0.72, material)
	arm_right = _make_limb("ArmRight", Vector3(0.4, 1.42, 0), 0.72, material)
	leg_left = _make_limb("LegLeft", Vector3(-0.17, 0.62, 0), 0.78, material)
	leg_right = _make_limb("LegRight", Vector3(0.17, 0.62, 0), 0.78, material)

func _make_limb(limb_name: String, pivot_position: Vector3, limb_length: float, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = limb_name
	pivot.position = pivot_position
	var mesh_instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.13
	mesh.height = limb_length
	mesh_instance.mesh = mesh
	mesh_instance.position.y = -limb_length * 0.42
	mesh_instance.material_override = material
	pivot.add_child(mesh_instance)
	add_child(pivot)
	return pivot

func _build_animations() -> void:
	if imported_actor_model != null:
		imported_animation_player = _find_animation_player(imported_actor_model)
		if imported_animation_player != null:
			var names := imported_animation_player.get_animation_list()
			imported_animation_names["idle"] = _find_clip_name(names, ["idle", "stand"])
			imported_animation_names["walk"] = _find_clip_name(names, ["walk"])
			imported_animation_names["run"] = _find_clip_name(names, ["run", "jog", "sprint"])
			if not String(imported_animation_names["idle"]).is_empty():
				_play_actor_animation("idle")
			else:
				push_warning("LAST EXIT: No named idle clip; keeping imported character in its default pose.")
		else:
			push_warning("LAST EXIT: Imported character has no AnimationPlayer.")
		rig = _find_rig(imported_actor_model)
		if rig != null:
			for i in rig.get_bone_count():
				rig_bones[String(rig.get_bone_name(i)).get_slice("_", 1)] = i
		return

	animation_player = AnimationPlayer.new()
	add_child(animation_player)
	var library := AnimationLibrary.new()
	library.add_animation("idle", _make_cycle(1.8, 0.0))
	library.add_animation("walk", _make_cycle(0.72, 0.55))
	library.add_animation("run", _make_cycle(0.46, 0.85))
	animation_player.add_animation_library("", library)
	animation_player.play("idle")

func _restore_procedural_character() -> void:
	if imported_actor_model != null:
		imported_actor_model.visible = false
		_show_procedural_meshes(self)

func _show_procedural_meshes(root: Node) -> void:
	for child in root.get_children():
		if child == imported_actor_model:
			continue
		if child is MeshInstance3D:
			child.visible = true
		_show_procedural_meshes(child)

func _find_animation_player(root: Node) -> AnimationPlayer:
	for child in root.get_children():
		if child is AnimationPlayer:
			return child
		var nested := _find_animation_player(child)
		if nested != null:
			return nested
	return null

func _find_clip_name(animation_names: PackedStringArray, aliases: Array[String]) -> String:
	for animation_name in animation_names:
		var normalized := animation_name.to_lower()
		for alias in aliases:
			if normalized == alias:
				return animation_name
	for animation_name in animation_names:
		var normalized := animation_name.to_lower()
		for alias in aliases:
			if normalized.contains(alias):
				return animation_name
	return ""

func _play_actor_animation(animation_name: String) -> void:
	motion_state = animation_name
	if imported_animation_player != null:
		var clip_name := String(imported_animation_names.get(animation_name, ""))
		if not clip_name.is_empty():
			if imported_animation_player.current_animation != clip_name:
				imported_animation_player.play(clip_name)
			return
		if imported_animation_player.is_playing():
			imported_animation_player.stop()
		return
	if animation_player != null and animation_player.has_animation(animation_name):
		if animation_player.current_animation != animation_name:
			animation_player.play(animation_name)

func _make_cycle(duration: float, swing: float) -> Animation:
	var animation := Animation.new()
	animation.length = duration
	animation.loop_mode = Animation.LOOP_LINEAR
	_add_rotation_track(animation, "ArmLeft", swing)
	_add_rotation_track(animation, "ArmRight", -swing)
	_add_rotation_track(animation, "LegLeft", -swing)
	_add_rotation_track(animation, "LegRight", swing)
	return animation

func _add_rotation_track(animation: Animation, node_name: String, swing: float) -> void:
	var track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track, NodePath(node_name + ":rotation"))
	animation.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	animation.track_insert_key(track, 0.0, Vector3(0, 0, 0))
	animation.track_insert_key(track, animation.length * 0.5, Vector3(-swing, 0, 0))
	animation.track_insert_key(track, animation.length, Vector3(0, 0, 0))

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.45, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.0, 5.2)
	camera.rotation.x = -0.12
	camera.current = true
	camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
	var screen_width := get_viewport().get_visible_rect().size.x
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	elif event is InputEventScreenTouch:
		if event.pressed and event.position.x < screen_width * 0.45:
			touch_points[event.index] = event.position
		elif not event.pressed:
			touch_points.erase(event.index)
			if touch_points.is_empty():
				mobile_move = Vector2.ZERO
	elif event is InputEventScreenDrag:
		if event.index in touch_points:
			var origin: Vector2 = touch_points[event.index]
			mobile_move = ((event.position - origin) / 75.0).limit_length(1.0)
		elif event.position.x >= screen_width * 0.45:
			_rotate_camera(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(delta: Vector2) -> void:
	yaw -= delta.x * mouse_sensitivity
	pitch = clamp(pitch - delta.y * mouse_sensitivity, -0.75, 0.35)
	rotation.y = yaw
	camera_pivot.rotation.x = pitch

func set_mobile_move(value: Vector2) -> void:
	mobile_move = value.limit_length(1.0)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	if mobile_move.length() > 0.05:
		input_vector = mobile_move
	input_vector = input_vector.limit_length(1.0)
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	var running := Input.is_action_pressed("run")
	var speed := run_speed if running else walk_speed
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 5.0 * delta)
	move_and_slide()

	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var next_animation := "run" if horizontal_speed > walk_speed + 0.5 and running else ("walk" if horizontal_speed > 0.25 else "idle")
	if not is_on_floor():
		next_animation = "jump"
	_play_actor_animation(next_animation)
	_update_rig_motion(delta)

func _find_rig(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var found := _find_rig(child)
		if found != null:
			return found
	return null

func _pose_bone(bone_name: String, axis: Vector3, angle: float, blend: float) -> void:
	if not rig_bones.has(bone_name):
		return
	var index: int = rig_bones[bone_name]
	var rest := rig.get_bone_rest(index).basis.get_rotation_quaternion()
	var local_axis := rig.get_bone_global_rest(index).basis.inverse() * axis
	var target := rest * Quaternion(local_axis.normalized(), angle)
	rig.set_bone_pose_rotation(index, rig.get_bone_pose_rotation(index).slerp(target, blend))

func _update_rig_motion(delta: float) -> void:
	if rig == null or not String(imported_animation_names.get(motion_state, "")).is_empty():
		return
	var blend := 1.0 - exp(-12.0 * delta)
	var moving := motion_state == "walk" or motion_state == "run"
	var running := motion_state == "run"
	motion_phase += delta * (11.0 if running else (7.0 if moving else 2.0))
	var swing := sin(motion_phase) * (0.75 if running else (0.42 if moving else 0.0))
	var airborne := motion_state == "jump"
	var arm_swing := sin(motion_phase) * (0.85 if running else (0.38 if moving else 0.025))
	var arm_drop := 1.15 if not airborne else 0.85
	_pose_arm("LeftArm", arm_drop, -arm_swing if not airborne else -0.5, blend)
	_pose_arm("RightArm", -arm_drop, arm_swing if not airborne else -0.5, blend)
	_pose_bone("LeftUpLeg", Vector3.RIGHT, swing if not airborne else -0.35, blend)
	_pose_bone("RightUpLeg", Vector3.RIGHT, -swing if not airborne else -0.35, blend)
	_pose_bone("LeftLeg", Vector3.RIGHT, maxf(0.0, -swing) * 0.9 if not airborne else 0.65, blend)
	_pose_bone("RightLeg", Vector3.RIGHT, maxf(0.0, swing) * 0.9 if not airborne else 0.65, blend)
	var elbow := 0.95 if running else (0.3 if moving else 0.12)
	_pose_bone("LeftForeArm", Vector3.RIGHT, -elbow - maxf(0.0, arm_swing) * 0.35, blend)
	_pose_bone("RightForeArm", Vector3.RIGHT, -elbow - maxf(0.0, -arm_swing) * 0.35, blend)
	_pose_bone("LeftHand", Vector3.RIGHT, -0.08 - arm_swing * 0.08, blend)
	_pose_bone("RightHand", Vector3.RIGHT, -0.08 + arm_swing * 0.08, blend)
	_pose_bone("Spine", Vector3.RIGHT, -0.12 if running else sin(motion_phase) * 0.015, blend)

func _pose_arm(bone_name: String, drop: float, swing: float, blend: float) -> void:
	if not rig_bones.has(bone_name):
		return
	var index: int = rig_bones[bone_name]
	var rest := rig.get_bone_rest(index).basis.get_rotation_quaternion()
	var inverse_basis := rig.get_bone_global_rest(index).basis.inverse()
	var drop_axis := (inverse_basis * Vector3.FORWARD).normalized()
	var swing_axis := (inverse_basis * Vector3.RIGHT).normalized()
	var target := rest * Quaternion(swing_axis, swing) * Quaternion(drop_axis, drop)
	rig.set_bone_pose_rotation(index, rig.get_bone_pose_rotation(index).slerp(target, blend))
