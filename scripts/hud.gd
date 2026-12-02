extends CanvasLayer
class_name LastExitHUD

var mission_label: Label
var detail_label: Label
var resource_label: Label
var toast_label: Label
var player: LastExitPlayer
var joystick_origin := Vector2.ZERO
var joystick_active := false

func _ready() -> void:
	_build_ui()

func bind_player(value: LastExitPlayer) -> void:
	player = value

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var top := PanelContainer.new()
	top.position = Vector2(18, 18)
	top.custom_minimum_size = Vector2(360, 112)
	root.add_child(top)
	var column := VBoxContainer.new()
	top.add_child(column)
	var title := Label.new()
	title.text = "آخر ممر  |  LAST EXIT"
	title.add_theme_font_size_override("font_size", 22)
	column.add_child(title)
	mission_label = Label.new()
	mission_label.text = "المهمة: استعد للانطلاق"
	mission_label.add_theme_font_size_override("font_size", 18)
	column.add_child(mission_label)
	detail_label = Label.new()
	detail_label.text = "استكشف المدينة وابدأ مهمتك الأولى"
	column.add_child(detail_label)
	resource_label = Label.new()
	resource_label.text = "طعام 5  |  ماء 5  |  مواد 3"
	column.add_child(resource_label)

	toast_label = Label.new()
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	toast_label.position.y = 145
	toast_label.add_theme_font_size_override("font_size", 22)
	root.add_child(toast_label)

	var help := Label.new()
	help.text = "WASD حركة  •  Shift ركض  •  Space قفز  •  اسحب يمين الشاشة لتحريك الكاميرا"
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	help.position = Vector2(18, -42)
	root.add_child(help)

	var build_button := Button.new()
	build_button.text = "بناء نقطة إمداد (3 مواد)"
	build_button.custom_minimum_size = Vector2(210, 52)
	build_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	build_button.position = Vector2(-230, -82)
	build_button.pressed.connect(_on_build_pressed)
	root.add_child(build_button)

	var jump_button := Button.new()
	jump_button.text = "قفز"
	jump_button.custom_minimum_size = Vector2(82, 52)
	jump_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	jump_button.position = Vector2(-320, -82)
	jump_button.button_down.connect(func(): Input.action_press("jump"))
	jump_button.button_up.connect(func(): Input.action_release("jump"))
	root.add_child(jump_button)

	var run_button := Button.new()
	run_button.text = "ركض"
	run_button.custom_minimum_size = Vector2(82, 52)
	run_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	run_button.position = Vector2(-410, -82)
	run_button.button_down.connect(func(): Input.action_press("run"))
	run_button.button_up.connect(func(): Input.action_release("run"))
	root.add_child(run_button)

func set_mission(title_text: String, description: String, index: int, total: int) -> void:
	mission_label.text = "المهمة %d/%d: %s" % [index, total, title_text]
	detail_label.text = description

func set_resources(food: int, water: int, materials: int) -> void:
	resource_label.text = "طعام %d  |  ماء %d  |  مواد %d" % [food, water, materials]

func show_toast(message: String) -> void:
	toast_label.text = message

func _on_build_pressed() -> void:
	if player and player.has_meta("mission_manager"):
		var manager = player.get_meta("mission_manager")
		if manager.materials >= 3:
			manager.materials -= 3
			manager.resources_changed.emit(manager.food, manager.water, manager.materials)
			show_toast("تم إنشاء نقطة إمداد جديدة")
			var marker := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(2.5, 1.3, 2.5)
			marker.mesh = mesh
			marker.position = player.global_position + -player.global_transform.basis.z * 5.0
			get_tree().current_scene.add_child(marker)
		else:
			show_toast("تحتاج إلى 3 مواد للبناء")
