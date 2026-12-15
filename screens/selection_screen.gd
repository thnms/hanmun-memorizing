extends Node2D

const QUIZ_SCREEN = preload("uid://bik2nf02x570k")
const CIRCLE_BUTTON = preload("uid://dwr2yrhu3eds1")
const UNIT_SELECTION_SCREEN_PATH := "res://screens/unit_selection_screen.tscn"

@onready var buttons: Control = $Buttons
@onready var camera_2d: Camera2D = $Camera2D
@onready var unit_select_button: Button = $HudLayer/TopBar/UnitSelectButton
@onready var credits_label: Label = $Label

var spacing: float = 136.0      # 버튼 사이의 세로 간격
var units: Array[Dictionary] = []
var hanja_list: Array[Hanja] = []

var _scrolling: float = -3000

func _ready() -> void:
	_reload_units()
	update_buttons()
	get_window().size_changed.connect(update_buttons)


func _reload_units() -> void:
	units = Hanja.load_units_with_all()
	var selected_unit := units[0]
	for u in units:
		if u["name"] == Hanja.selected_unit_name:
			selected_unit = u
			break
	Hanja.selected_unit_name = selected_unit["name"]
	hanja_list = selected_unit["hanjas"]
	unit_select_button.text = "%s (%d자)  ›" % [Hanja.selected_unit_name, hanja_list.size()]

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


func _on_unit_select_button_pressed() -> void:
	get_tree().change_scene_to_file(UNIT_SELECTION_SCREEN_PATH)


func _on_animated_sprite_2d_animation_looped() -> void:
	pass # Replace with function body.
