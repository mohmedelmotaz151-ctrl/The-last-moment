extends CanvasLayer
class_name LastExitHUD

var mission_label: Label
var detail_label: Label
var resource_label: Label
var toast_label: Label
var rescue_label: Label
var player: LastExitPlayer
var drive_panel: PanelContainer
var movement_controls: Control
var vehicle_controls: Control
var interact_button: Button

func _ready() -> void:
	_build_ui()

func bind_player(value: LastExitPlayer) -> void:
	player = value

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var top := PanelContainer.new()
	top.position = Vector2(18, 18)
	top.custom_minimum_size = Vector2(370, 112)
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
	rescue_label = Label.new()
	rescue_label.text = "الناجون: 0/3"
	rescue_label.add_theme_font_size_override("font_size", 16)
	column.add_child(rescue_label)

	toast_label = Label.new()
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	toast_label.position.y = 145
	toast_label.add_theme_font_size_override("font_size", 22)
	root.add_child(toast_label)

	var help := Label.new()
	help.text = "اسحب يمين الشاشة للكاميرا"
	help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	help.position = Vector2(18, -42)
	root.add_child(help)

	var build_button := Button.new()
	build_button.text = "بناء نقطة إمداد (3 مواد)"
	build_button.custom_minimum_size = Vector2(210, 50)
	build_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	build_button.position = Vector2(-230, -82)
	build_button.pressed.connect(_on_build_pressed)
	root.add_child(build_button)

	interact_button = Button.new()
	interact_button.text = "ركوب السيارة"
	interact_button.custom_minimum_size = Vector2(125, 48)
	interact_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	interact_button.offset_left = 18
	interact_button.offset_top = -82
	interact_button.offset_right = 198
	interact_button.offset_bottom = -34
	interact_button.button_down.connect(func(): Input.action_press("interact"))
	interact_button.button_up.connect(func(): Input.action_release("interact"))
	root.add_child(interact_button)

	drive_panel = PanelContainer.new()
	drive_panel.custom_minimum_size = Vector2(190, 145)
	drive_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	drive_panel.position = Vector2(-205, -145)
	root.add_child(drive_panel)
	var drive_grid := GridContainer.new()
	drive_grid.columns = 3
	drive_panel.add_child(drive_grid)
	_add_drive_button(drive_grid, "↑", "drive_forward")
	_add_drive_button(drive_grid, "←", "drive_left")
	_add_drive_button(drive_grid, "↓", "drive_back")
	_add_drive_button(drive_grid, "→", "drive_right")
	drive_panel.visible = false
	_build_touch_controls(root)

func _add_drive_button(parent: GridContainer, caption: String, action_name: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(54, 48)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	parent.add_child(button)

func set_driving_controls(active: bool) -> void:
	if drive_panel:
		drive_panel.visible = false
	if vehicle_controls:
		vehicle_controls.visible = active
	if interact_button:
		interact_button.text = "نزول من السيارة" if active else "ركوب السيارة"
	if movement_controls:
		movement_controls.visible = not active

func set_mission(title_text: String, description: String, index: int, total: int) -> void:
	mission_label.text = "المهمة %d/%d: %s" % [index, total, title_text]
	detail_label.text = description

func set_rescue_status(rescued: int, total: int, prompt: String) -> void:
	if rescue_label:
		rescue_label.text = "الناجون: %d/%d  |  %s" % [rescued, total, prompt]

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

func _build_touch_controls(root: Control) -> void:
	movement_controls = Control.new()
	root.add_child(movement_controls)
	movement_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	movement_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_touch_action("↑", "move_forward", Vector2(0, 1), Vector2(100, -280))
	_add_touch_action("←", "move_left", Vector2(0, 1), Vector2(20, -200))
	_add_touch_action("↓", "move_back", Vector2(0, 1), Vector2(100, -200))
	_add_touch_action("→", "move_right", Vector2(0, 1), Vector2(180, -200))
	_add_touch_action("RUN", "run", Vector2(1, 1), Vector2(-190, -200))
	_add_touch_action("JUMP", "jump", Vector2(1, 1), Vector2(-100, -200))
	vehicle_controls = Control.new()
	root.add_child(vehicle_controls)
	vehicle_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vehicle_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_touch_action("←", "drive_left", Vector2(0, 1), Vector2(20, -200), vehicle_controls)
	_add_touch_action("→", "drive_right", Vector2(0, 1), Vector2(110, -200), vehicle_controls)
	_add_touch_action("↑", "drive_forward", Vector2(1, 1), Vector2(-190, -200), vehicle_controls)
	_add_touch_action("↓", "drive_back", Vector2(1, 1), Vector2(-100, -200), vehicle_controls)
	vehicle_controls.visible = false

func _add_touch_action(caption: String, action: String, anchor: Vector2, offset: Vector2, parent: Control = null) -> void:
	var holder := Control.new()
	var target := parent if parent != null else movement_controls
	target.add_child(holder)
	holder.anchor_left = anchor.x
	holder.anchor_right = anchor.x
	holder.anchor_top = anchor.y
	holder.anchor_bottom = anchor.y
	holder.offset_left = offset.x
	holder.offset_top = offset.y
	holder.offset_right = offset.x + 72
	holder.offset_bottom = offset.y + 72
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var image := Image.create(72, 72, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.08, 0.12, 0.16, 0.75))
	var pressed_image := Image.create(72, 72, false, Image.FORMAT_RGBA8)
	pressed_image.fill(Color(0.2, 0.55, 0.7, 0.9))
	var button := TouchScreenButton.new()
	button.texture_normal = ImageTexture.create_from_image(image)
	button.texture_pressed = ImageTexture.create_from_image(pressed_image)
	button.action = action
	holder.add_child(button)
	var label := Label.new()
	label.text = caption
	label.size = Vector2(72, 72)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 22)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(label)
