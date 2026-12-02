extends Node
class_name LastExitMissionManager

signal mission_changed(title: String, description: String, index: int, total: int)
signal resources_changed(food: int, water: int, materials: int)
signal mission_completed(title: String)

var missions := [
	{"title": "الماء أولاً", "description": "اذهب إلى نقطة الإمدادات واجمع الماء", "target": Vector3(0, 0, -24), "reward": [0, 3, 1]},
	{"title": "مساعدة الجيران", "description": "وصل إلى نقطة التجمع لمساعدة المدنيين", "target": Vector3(34, 0, 18), "reward": [3, 1, 2]},
	{"title": "تأمين المركز", "description": "عد إلى مركز الإنقاذ لتسليم الإمدادات", "target": Vector3(-30, 0, 24), "reward": [2, 2, 3]}
]
var current_index := 0
var food := 5
var water := 5
var materials := 3
var player: Node3D

func bind_player(value: Node3D) -> void:
	player = value
	_emit_state()

func _process(_delta: float) -> void:
	if player == null or current_index >= missions.size():
		return
	var target: Vector3 = missions[current_index]["target"]
	if player.global_position.distance_to(target) < 4.0:
		_complete_current()

func _complete_current() -> void:
	var mission: Dictionary = missions[current_index]
	var reward: Array = mission["reward"]
	food += int(reward[0])
	water += int(reward[1])
	materials += int(reward[2])
	mission_completed.emit(String(mission["title"]))
	current_index += 1
	_emit_state()

func _emit_state() -> void:
	if current_index < missions.size():
		var mission: Dictionary = missions[current_index]
		mission_changed.emit(String(mission["title"]), String(mission["description"]), current_index + 1, missions.size())
	else:
		mission_changed.emit("أحسنت!", "أكملت مهام البداية. وسّع مركز الإنقاذ وابنِ مرافق جديدة.", missions.size(), missions.size())
	resources_changed.emit(food, water, materials)
