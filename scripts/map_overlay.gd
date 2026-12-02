extends CanvasLayer
class_name LastExitMapOverlay

const MapViewScript = preload("res://scripts/map_view.gd")

var player: Node3D
var mission_manager: LastExitMissionManager
var map_view
var map_panel: PanelContainer
var toggle_button: Button

func _ready() -> void:
	layer = 5
	_build_ui()

func setup(player_node: Node3D, missions: LastExitMissionManager, civilian_nodes: Array[LastExitCivilian]) -> void:
	player = player_node
	mission_manager = missions
	map_view.player = player
	map_view.mission_manager = mission_manager
	for civilian in civilian_nodes:
		map_view.civilian_positions.append(civilian.global_position)
	map_view.queue_redraw()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	toggle_button = Button.new()
	toggle_button.text = "الخريطة"
	toggle_button.custom_minimum_size = Vector2(112, 46)
	toggle_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	toggle_button.position = Vector2(-130, 18)
	toggle_button.pressed.connect(_toggle_map)
	root.add_child(toggle_button)

	map_panel = PanelContainer.new()
	map_panel.custom_minimum_size = Vector2(340, 390)
	map_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	map_panel.position = Vector2(-170, -195)
	root.add_child(map_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	map_panel.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "خريطة المدينة"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	header.add_child(title)
	var close_button := Button.new()
	close_button.text = "إغلاق"
	close_button.pressed.connect(_toggle_map)
	header.add_child(close_button)

	map_view = MapViewScript.new()
	map_view.custom_minimum_size = Vector2(300, 300)
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(map_view)

	var hint := Label.new()
	hint.text = "الأخضر: الإنقاذ  •  الأزرق: الإمدادات  •  الأصفر: التجمع"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)
	map_panel.visible = false

func _toggle_map() -> void:
	map_panel.visible = not map_panel.visible
	toggle_button.text = "إخفاء الخريطة" if map_panel.visible else "الخريطة"
	if map_panel.visible:
		map_view.queue_redraw()
