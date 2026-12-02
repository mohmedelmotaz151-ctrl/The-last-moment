extends CanvasLayer
class_name LastExitCinematicManager

signal intro_finished

var overlay: ColorRect
var panel: PanelContainer
var heading: Label
var speaker: Label
var message: Label
var progress: Label
var next_button: Button
var skip_button: Button
var sequence: Array[Dictionary] = [
	{"heading": "آخر ممر", "speaker": "الراوي", "message": "مدينة أنهكها انقطاع الخدمات… لكن أهلها لم يفقدوا الأمل."},
	{"heading": "بداية الحكاية", "speaker": "الراوي", "message": "تصل إلى الحي بعد رحلة طويلة. أمامك مهمة واحدة: مساعدة الناس وإعادة الحياة إلى مركز الإنقاذ."},
	{"heading": "نداء استغاثة", "speaker": "مسؤول المركز", "message": "نحتاج إلى الماء والطعام والمواد الأساسية. ابدأ من مخزن الإمدادات، ثم ساعد أهل الحي وأعد ما تجمعه إلى المركز."}
]
var sequence_index := 0
var intro_active := false

func _ready() -> void:
	_build_interface()
	call_deferred("play_intro")

func _build_interface() -> void:
	overlay = ColorRect.new()
	overlay.color = Color(0.015, 0.025, 0.04, 0.88)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 300)
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	heading = Label.new()
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	column.add_child(heading)

	progress = Label.new()
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress.add_theme_font_size_override("font_size", 14)
	column.add_child(progress)

	speaker = Label.new()
	speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	speaker.add_theme_font_size_override("font_size", 19)
	column.add_child(speaker)

	message = Label.new()
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.custom_minimum_size = Vector2(500, 100)
	message.add_theme_font_size_override("font_size", 20)
	column.add_child(message)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(buttons)

	next_button = Button.new()
	next_button.text = "التالي"
	next_button.custom_minimum_size = Vector2(150, 48)
	next_button.pressed.connect(_advance)
	buttons.add_child(next_button)

	skip_button = Button.new()
	skip_button.text = "تخطي المقدمة"
	skip_button.custom_minimum_size = Vector2(150, 48)
	skip_button.pressed.connect(_finish_intro)
	buttons.add_child(skip_button)

func play_intro() -> void:
	intro_active = true
	sequence_index = 0
	_show_intro_page()

func _show_intro_page() -> void:
	if sequence_index >= sequence.size():
		_finish_intro()
		return
	var page: Dictionary = sequence[sequence_index]
	heading.text = String(page["heading"])
	speaker.text = String(page["speaker"])
	message.text = String(page["message"])
	progress.text = "المشهد %d من %d" % [sequence_index + 1, sequence.size()]
	next_button.text = "ابدأ اللعب" if sequence_index == sequence.size() - 1 else "التالي"
	overlay.visible = true

func _advance() -> void:
	if not intro_active:
		overlay.visible = false
		return
	sequence_index += 1
	_show_intro_page()

func _finish_intro() -> void:
	intro_active = false
	overlay.visible = false
	intro_finished.emit()

func show_mission(title_text: String, description: String, index: int, total: int) -> void:
	heading.text = "هدف جديد"
	progress.text = "المهمة %d من %d" % [index, total]
	speaker.text = title_text
	message.text = description
	next_button.text = "متابعة"
	skip_button.visible = false
	overlay.visible = true
	intro_active = false

func show_completion(title_text: String) -> void:
	heading.text = "اكتملت المهمة"
	progress.text = "إنجاز جديد"
	speaker.text = "مركز الإنقاذ"
	message.text = "أحسنت! تم إنجاز: " + title_text
	next_button.text = "متابعة"
	skip_button.visible = false
	overlay.visible = true
	intro_active = false

func _on_continue_pressed() -> void:
	overlay.visible = false
