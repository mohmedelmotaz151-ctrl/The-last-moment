extends Node
class_name LastExitRescueManager

signal rescue_status_changed(rescued: int, total: int, prompt: String)
signal civilian_rescued(name: String)

var player: Node3D
var safe_position := Vector3(-30, 0, 24)
var civilians: Array[LastExitCivilian] = []
var rescued_count := 0
var active_civilian: LastExitCivilian

func setup(player_node: Node3D, civilian_nodes: Array[LastExitCivilian]) -> void:
	player = player_node
	civilians = civilian_nodes
	_emit_status("اقترب من أحد المدنيين واضغط E لمساعدته")

func _process(_delta: float) -> void:
	if player == null:
		return
	if active_civilian != null and active_civilian.state == LastExitCivilian.State.FOLLOWING:
		if active_civilian.global_position.distance_to(safe_position) < 6.0:
			active_civilian.mark_rescued()
			rescued_count += 1
			civilian_rescued.emit(active_civilian.display_name)
			active_civilian = null
			_emit_status("عاد مدني إلى الأمان")
			return
		_emit_status("أوصل المدني إلى مركز الإنقاذ")
		return

	var nearest: LastExitCivilian
	var nearest_distance := 3.5
	for civilian in civilians:
		if not is_instance_valid(civilian) or civilian.state != LastExitCivilian.State.WAITING:
			continue
		var distance := player.global_position.distance_to(civilian.global_position)
		if distance < nearest_distance:
			nearest = civilian
			nearest_distance = distance
	if nearest != null:
		_emit_status("اضغط E لمرافقة " + nearest.display_name)
		if Input.is_action_just_pressed("interact"):
			active_civilian = nearest
			active_civilian.begin_follow(player, Vector3(1.2, 0, 1.2))
			_emit_status("رافق المدني إلى مركز الإنقاذ")
	else:
		_emit_status("اقترب من أحد المدنيين واضغط E لمساعدته")

func _emit_status(prompt: String) -> void:
	rescue_status_changed.emit(rescued_count, civilians.size(), prompt)
