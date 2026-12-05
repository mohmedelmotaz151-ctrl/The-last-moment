extends Node3D
class_name LastExitCivilian

enum State { WAITING, FOLLOWING, RESCUED }

@export var display_name := "مدني"
var state: State = State.WAITING
var follow_target: Node3D
var follow_offset := Vector3.ZERO
var body_mesh: MeshInstance3D
var status_label: Label3D
var animation_player: AnimationPlayer
var previous_position := Vector3.ZERO
var arm_left: Node3D
var arm_right: Node3D
var leg_left: Node3D
var leg_right: Node3D

func _ready() -> void:
	_build_visual()
	LastExitModelLibrary.new().attach_actor_model(self, "res://assets/models/characters/civilian.glb", 1.0, Vector3.ZERO)
	_build_animations()
	previous_position = global_position

func _process(delta: float) -> void:
	if state == State.FOLLOWING and is_instance_valid(follow_target):
		var target_position: Vector3 = follow_target.global_position + follow_offset
		var flat_target := Vector3(target_position.x, global_position.y, target_position.z)
		global_position = global_position.move_toward(flat_target, 3.2 * delta)
		if global_position.distance_to(flat_target) > 0.2:
			look_at(Vector3(flat_target.x, global_position.y, flat_target.z), Vector3.UP)
	var moved_distance := global_position.distance_to(previous_position)
	if state == State.FOLLOWING and moved_distance > 0.01:
		if animation_player.current_animation != "walk":
			animation_player.play("walk")
	else:
		if animation_player.current_animation != "idle":
			animation_player.play("idle")
	previous_position = global_position

func begin_follow(target: Node3D, offset: Vector3) -> void:
	if state != State.WAITING:
		return
	follow_target = target
	follow_offset = offset
	state = State.FOLLOWING
	_update_label("يتبعك إلى مركز الإنقاذ")

func mark_rescued() -> void:
	state = State.RESCUED
	follow_target = null
	_update_label("تم الإنقاذ")
	if body_mesh:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.2, 0.72, 0.38)
		body_mesh.material_override = material
	animation_player.play("idle")

func _build_visual() -> void:
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.58, 0.43, 0.29)
	cloth.roughness = 0.95
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.48, 0.31, 0.22)

	body_mesh = MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.29
	capsule.height = 1.15
	body_mesh.mesh = capsule
	body_mesh.position.y = 1.05
	body_mesh.material_override = cloth
	add_child(body_mesh)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position.y = 1.82
	head.material_override = skin
	add_child(head)

	arm_left = _make_limb("ArmLeft", Vector3(-0.38, 1.43, 0), 0.72, cloth)
	arm_right = _make_limb("ArmRight", Vector3(0.38, 1.43, 0), 0.72, cloth)
	leg_left = _make_limb("LegLeft", Vector3(-0.17, 0.58, 0), 0.78, cloth)
	leg_right = _make_limb("LegRight", Vector3(0.17, 0.58, 0), 0.78, cloth)

	var collision := StaticBody3D.new()
	var shape_node := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.55
	shape_node.shape = shape
	shape_node.position.y = 0.85
	collision.add_child(shape_node)
	add_child(collision)

	status_label = Label3D.new()
	status_label.text = display_name + "\nبحاجة إلى المساعدة"
	status_label.position.y = 2.35
	status_label.font_size = 28
	status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_label.modulate = Color(1.0, 0.92, 0.72)
	add_child(status_label)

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
	animation_player = AnimationPlayer.new()
	add_child(animation_player)
	var library := AnimationLibrary.new()
	library.add_animation("idle", _make_cycle(1.8, 0.0))
	library.add_animation("walk", _make_cycle(0.72, 0.55))
	animation_player.add_animation_library("", library)
	animation_player.play("idle")

func _make_cycle(duration: float, swing: float) -> Animation:
	var animation := Animation.new()
	animation.length = duration
	animation.loop_mode = Animation.LOOP_LINEAR
	_add_rotation_track(animation, "ArmLeft", 0.0, swing)
	_add_rotation_track(animation, "ArmRight", 0.0, -swing)
	_add_rotation_track(animation, "LegLeft", 0.0, -swing)
	_add_rotation_track(animation, "LegRight", 0.0, swing)
	return animation

func _add_rotation_track(animation: Animation, node_name: String, neutral: float, swing: float) -> void:
	var track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track, NodePath(node_name + ":rotation"))
	animation.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	animation.track_insert_key(track, 0.0, Vector3(neutral, 0, 0))
	animation.track_insert_key(track, animation.length * 0.5, Vector3(-swing, 0, 0))
	animation.track_insert_key(track, animation.length, Vector3(neutral, 0, 0))

func _update_label(value: String) -> void:
	if status_label:
		status_label.text = display_name + "\n" + value
