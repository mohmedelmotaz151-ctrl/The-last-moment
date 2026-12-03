extends Control
class_name LastExitMapView

var player: Node3D
var mission_manager: LastExitMissionManager
var civilian_positions: Array[Vector3] = []
var rescue_position := Vector3(-30, 0, 24)
var supply_position := Vector3(0, 0, -24)
var meeting_position := Vector3(34, 0, 18)
var map_scale := 1.12

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	draw_rect(bounds, Color(0.055, 0.075, 0.085, 0.98), true)
	var center := size * 0.5
	var scale_value: float = minf(size.x, size.y) / 260.0
	# City blocks and the nine north-south/east-west streets.
	for i in range(-4, 5):
		var road_x: float = center.x + float(i * 28) * scale_value
		var road_y: float = center.y - float(i * 28) * scale_value
		draw_rect(Rect2(Vector2(road_x - 4.0 * scale_value, 0), Vector2(8.0 * scale_value, size.y)), Color(0.22, 0.24, 0.24))
		draw_rect(Rect2(Vector2(0, road_y - 4.0 * scale_value), Vector2(size.x, 8.0 * scale_value)), Color(0.22, 0.24, 0.24))
	# Simplified building blocks.
	for x in range(-3, 4):
		for z in range(-3, 4):
			if abs(x) < 2 and abs(z) < 2:
				continue
			var p := _to_map(Vector3(x * 28 + 13, 0, z * 28 + 13), center, scale_value)
			draw_rect(Rect2(p - Vector2(5, 5) * scale_value, Vector2(10, 10) * scale_value), Color(0.38, 0.34, 0.28))
	# Main landmarks.
	_draw_marker(rescue_position, center, scale_value, Color(0.18, 0.86, 0.48), "مركز الإنقاذ")
	_draw_marker(supply_position, center, scale_value, Color(0.25, 0.62, 1.0), "الإمدادات")
	_draw_marker(meeting_position, center, scale_value, Color(1.0, 0.68, 0.2), "التجمع")
	_draw_marker(Vector3(-94, 0, -78), center, scale_value, Color(0.85, 0.78, 0.58), "برج الفاتح")
	_draw_marker(Vector3(78, 0, -80), center, scale_value, Color(0.22, 0.7, 0.78), "جزيرة توتي")
	_draw_marker(Vector3(78, 0, -57), center, scale_value, Color(0.22, 0.7, 0.78), "جسر النيل الأزرق")
	_draw_marker(Vector3(-88, 0, 72), center, scale_value, Color(0.86, 0.55, 0.3), "سوق أم درمان")
	for i in range(civilian_positions.size()):
		_draw_marker(civilian_positions[i], center, scale_value, Color(0.95, 0.78, 0.82), "مدني")
	# Current objective route and direction arrow.
	if player != null and is_instance_valid(player):
		var player_point := _to_map(player.global_position, center, scale_value)
		var target: Variant = _current_target()
		if target != null:
			var target_point := _to_map(target, center, scale_value)
			draw_line(player_point, target_point, Color(1.0, 0.83, 0.24), 3.0, true)
			var direction := (target_point - player_point).normalized()
			if direction.length() > 0.1:
				var side := Vector2(-direction.y, direction.x)
				var arrow := PackedVector2Array([
					player_point + direction * 18.0,
					player_point - direction * 8.0 + side * 9.0,
					player_point - direction * 8.0 - side * 9.0
				])
				draw_colored_polygon(arrow, Color(1.0, 0.83, 0.24))
		draw_circle(player_point, 7.0, Color.WHITE)
		draw_arc(player_point, 10.0, 0.0, TAU, 32, Color(0.08, 0.08, 0.08), 2.0)
	_draw_legend()

func _to_map(world_position: Vector3, center: Vector2, scale_value: float) -> Vector2:
	return center + Vector2(world_position.x, -world_position.z) * scale_value

func _draw_marker(world_position: Vector3, center: Vector2, scale_value: float, color: Color, caption: String) -> void:
	var point := _to_map(world_position, center, scale_value)
	draw_circle(point, 6.0, color)
	draw_arc(point, 8.0, 0.0, TAU, 24, Color(0.02, 0.02, 0.02), 1.5)
	var font := ThemeDB.fallback_font
	if font:
		draw_string(font, point + Vector2(9, -7), caption, HORIZONTAL_ALIGNMENT_LEFT, 110, 12, Color.WHITE)

func _current_target():
	if mission_manager == null or mission_manager.current_index >= mission_manager.missions.size():
		return null
	return mission_manager.missions[mission_manager.current_index]["target"]

func _draw_legend() -> void:
	var font := ThemeDB.fallback_font
	if not font:
		return
	var y := size.y - 12.0
	draw_circle(Vector2(14, y - 4), 5, Color.WHITE)
	draw_string(font, Vector2(24, y), "أنت", HORIZONTAL_ALIGNMENT_LEFT, 45, 11, Color.WHITE)
	draw_circle(Vector2(82, y - 4), 5, Color(1.0, 0.83, 0.24))
	draw_string(font, Vector2(92, y), "اتجاه الهدف", HORIZONTAL_ALIGNMENT_LEFT, 90, 11, Color.WHITE)
