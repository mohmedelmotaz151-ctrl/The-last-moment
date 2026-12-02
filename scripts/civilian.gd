extends Node3D
class_name LastExitCivilian

enum State { WAITING, FOLLOWING, RESCUED }

@export var display_name := "مدني"
var state: State = State.WAITING
var follow_target: Node3D
var follow_offset := Vector3.ZERO
var body_mesh: MeshInstance3D
var status_label: Label3D

func _ready() -> void:
	_build_visual()

func _process(delta: float) -> void:
	if state != State.FOLLOWING or not is_instance_valid(follow_target):
		return
	var target_position: Vector3 = follow_target.global_position + follow_offset
	var flat_target := Vector3(target_position.x, global_position.y, target_position.z)
	global_position = global_position.move_toward(flat_target, 3.2 * delta)
	if global_position.distance_to(flat_target) > 0.2:
		look_at(Vector3(flat_target.x, global_position.y, flat_target.z), Vector3.UP)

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

func _build_visual() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.34
	capsule.height = 1.55
	body.mesh = capsule
	body.position.y = 0.78
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.58, 0.43, 0.29)
	material.roughness = 0.95
	body.material_override = material
	body_mesh = body
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position.y = 1.68
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.48, 0.31, 0.22)
	head.material_override = skin
	add_child(head)

	var collision := StaticBody3D.new()
	var shape_node := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.65
	shape_node.shape = shape
	shape_node.position.y = 0.8
	collision.add_child(shape_node)
	add_child(collision)

	status_label = Label3D.new()
	status_label.text = display_name + "\nبحاجة إلى المساعدة"
	status_label.position.y = 2.25
	status_label.font_size = 28
	status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_label.modulate = Color(1.0, 0.92, 0.72)
	add_child(status_label)

func _update_label(value: String) -> void:
	if status_label:
		status_label.text = display_name + "\n" + value
