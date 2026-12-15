extends Node2D

const QUIZ_SCREEN = preload("uid://bik2nf02x570k")
const CIRCLE_BUTTON = preload("uid://dwr2yrhu3eds1")

@onready var buttons: Control = $Buttons
@onready var camera_2d: Camera2D = $Camera2D
@onready var json_modal: PanelContainer = $HudLayer/JsonModal
@onready var unit_option_button: OptionButton = $HudLayer/TopBar/UnitOptionButton
@onready var credits_label: Label = $Label
@onready var unit_name_input: LineEdit = $HudLayer/JsonModal/Margin/VBox/UnitNameInput
@onready var json_input: TextEdit = $HudLayer/JsonModal/Margin/VBox/JsonInput
@onready var status_label: Label = $HudLayer/JsonModal/Margin/VBox/StatusLabel

const ALL_UNITS_NAME := "전체 단원"

var spacing: float = 136.0      # 버튼 사이의 세로 간격
var units: Array[Dictionary] = []
var current_unit_index: int = 0
var hanja_list: Array[Hanja] = []

var _scrolling: float = -3000

func _ready() -> void:
	_reload_units()
	update_buttons()
	get_window().size_changed.connect(update_buttons)


func _reload_units(select_name: String = "") -> void:
	var loaded_units := Hanja.load_all_units()
	if loaded_units.is_empty():
		loaded_units = [{"name": "기본 단원", "hanjas": Hanja.load_list()}]

	var all_hanjas: Array[Hanja] = []
	var seen_hanjas: Dictionary = {}
	for u in loaded_units:
		for h in u["hanjas"]:
			if not seen_hanjas.has(h.hanja_string):
				seen_hanjas[h.hanja_string] = true
				all_hanjas.append(h)

	units = [{"name": ALL_UNITS_NAME, "hanjas": all_hanjas}]
	units.append_array(loaded_units)

	unit_option_button.clear()
	var target_idx := 0
	for i in range(units.size()):
		var u_name: String = units[i]["name"]
		unit_option_button.add_item(u_name)
		if not select_name.is_empty() and u_name == select_name:
			target_idx = i

	current_unit_index = clampi(target_idx, 0, units.size() - 1)
	unit_option_button.select(current_unit_index)
	hanja_list = units[current_unit_index]["hanjas"]

func _process(delta: float) -> void:
	if _scrolling == -3000:
		return
	elif _scrolling <= 0:
		pull_cam_start()
		_scrolling = -3000
	_scrolling -= delta


func spawn_buttons():
	var size = get_viewport_rect().size
	var start_y := maxf(96.0, (size.y - (2.0 * spacing + 100.0)) * 0.45)

	var all_button = CIRCLE_BUTTON.instantiate()
	buttons.add_child(all_button)
	all_button.icon_type = all_button.IconType.ALL
	all_button.label_text = "전체"
	all_button.button_color = Color("#8e24aa")
	all_button.pressed.connect(_start_all_quiz)
	all_button.position = Vector2((size.x / 2.0) - all_button.radius, start_y)

	for i in range(2):
		var new_button = CIRCLE_BUTTON.instantiate()
		buttons.add_child(new_button)
		if i % 2 == 0:
			new_button.icon_type = new_button.IconType.WRITING
			new_button.label_text = "쓰기"
			new_button.button_color = Color("#009632")
			new_button.pressed.connect(_start_writing_quiz)
		else:
			new_button.icon_type = new_button.IconType.READING
			new_button.label_text = "읽기"
			new_button.button_color = Color("#1e88e5")
			new_button.pressed.connect(_start_reading_quiz)

		new_button.position = Vector2((size.x / 2.0) - new_button.radius, start_y + (i + 1) * spacing)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MouseButton.MOUSE_BUTTON_WHEEL_UP:
			camera_2d.position.y -= 20
			if camera_2d.position.y < 0:
				_scrolling = 0.1
			else:
				_scrolling = -3000
		elif event.button_index == MouseButton.MOUSE_BUTTON_WHEEL_DOWN:
			camera_2d.position.y += 20
			_scrolling = -3000
	elif event is InputEventScreenDrag:
		if event.relative.y > 0:
			camera_2d.position.y -= 20
			if camera_2d.position.y < 0:
				_scrolling = 0.1
			else:
				_scrolling = -3000
		elif event.relative.y < 0:
			camera_2d.position.y += 20
			_scrolling = -3000


func update_buttons() -> void:
	for c in buttons.get_children():
		c.queue_free()
	spawn_buttons()
	if credits_label:
		credits_label.position.x = (get_viewport_rect().size.x - credits_label.size.x) * 0.5


func pull_cam_start() -> void:
	camera_2d.position.y = 0


func _start_all_quiz() -> void:
	var qs = QUIZ_SCREEN.instantiate()
	qs.generate_quiz(hanja_list)
	get_tree().change_scene_to_node(qs)


func _start_writing_quiz() -> void:
	var qs = QUIZ_SCREEN.instantiate()
	qs.generate_quiz(hanja_list, [qs.QuizType.WRITING])
	get_tree().change_scene_to_node(qs)


func _start_reading_quiz() -> void:
	var qs = QUIZ_SCREEN.instantiate()
	qs.generate_quiz(hanja_list, [qs.QuizType.READING])
	get_tree().change_scene_to_node(qs)


## 임시
func _tempoary_function() -> void:
	var qs = QUIZ_SCREEN.instantiate()
	qs.generate_quiz(hanja_list)
	get_tree().change_scene_to_node(qs)


func _on_unit_selected(index: int) -> void:
	if index < 0 or index >= units.size():
		return
	current_unit_index = index
	hanja_list = units[index]["hanjas"]


func _on_add_json_button_pressed() -> void:
	status_label.text = ""
	if current_unit_index >= 0 and current_unit_index < units.size():
		var current_name: String = units[current_unit_index]["name"]
		unit_name_input.text = "" if current_name == ALL_UNITS_NAME else current_name
	json_modal.visible = true
	json_input.grab_focus()


func _on_json_close_pressed() -> void:
	json_modal.visible = false


func _get_target_unit_name() -> String:
	var entered := unit_name_input.text.strip_edges()
	if not entered.is_empty() and entered != ALL_UNITS_NAME:
		return entered
	if current_unit_index >= 0 and current_unit_index < units.size():
		var current_name: String = units[current_unit_index]["name"]
		if current_name != ALL_UNITS_NAME:
			return current_name
	return "새 단원"


func _find_unit_index(unit_name: String) -> int:
	for i in range(units.size()):
		if units[i]["name"] == unit_name:
			return i
	return -1


func _on_json_append_pressed() -> void:
	var parsed := Hanja.from_json(json_input.text)
	if parsed.is_empty():
		status_label.text = "JSON 형식이 올바르지 않거나 추가할 한자가 없습니다."
		return
	var target_name := _get_target_unit_name()
	var idx := _find_unit_index(target_name)
	var updated_list: Array[Hanja] = []
	if idx >= 0:
		updated_list.append_array(units[idx]["hanjas"])
	updated_list.append_array(parsed)
	Hanja.save_unit(target_name, updated_list)
	_reload_units(target_name)
	status_label.text = "'%s'에 %d개 추가됨 (총 %d개)" % [target_name, parsed.size(), hanja_list.size()]


func _on_json_replace_pressed() -> void:
	var parsed := Hanja.from_json(json_input.text)
	if parsed.is_empty():
		status_label.text = "JSON 형식이 올바르지 않거나 추가할 한자가 없습니다."
		return
	var target_name := _get_target_unit_name()
	Hanja.save_unit(target_name, parsed)
	_reload_units(target_name)
	status_label.text = "'%s' %d개 한자로 저장됨" % [target_name, hanja_list.size()]


func _on_animated_sprite_2d_animation_looped() -> void:
	pass # Replace with function body.
