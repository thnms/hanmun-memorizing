extends Control

const SELECTION_SCREEN_PATH := "uid://dcco4oojvbp64"
const JSON_ADD_SCREEN_PATH := "res://screens/json_add_screen.tscn"

@onready var unit_list: VBoxContainer = $Margin/VBox/UnitScroll/UnitList

var units: Array[Dictionary] = []


func _ready() -> void:
	_reload_units()


func _reload_units() -> void:
	units = Hanja.load_units_with_all()
	for child in unit_list.get_children():
		child.queue_free()

	for u in units:
		var u_name: String = u["name"]
		var u_hanjas: Array = u["hanjas"]
		var is_selected := (u_name == Hanja.selected_unit_name)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 56)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 18)
		btn.text = ("✓  %s (%d자)" if is_selected else "%s (%d자)") % [u_name, u_hanjas.size()]

		if is_selected:
			var selected_style := StyleBoxFlat.new()
			selected_style.bg_color = Color(0.91, 0.95, 1.0, 1.0)
			selected_style.border_color = Color(0.118, 0.533, 0.898, 1.0)
			selected_style.set_border_width_all(2)
			selected_style.border_width_bottom = 3
			selected_style.set_corner_radius_all(12)
			selected_style.content_margin_left = 14
			selected_style.content_margin_right = 14
			selected_style.content_margin_top = 8
			selected_style.content_margin_bottom = 10
			btn.add_theme_stylebox_override("normal", selected_style)

		btn.pressed.connect(_on_unit_button_pressed.bind(u_name))
		unit_list.add_child(btn)


func _on_unit_button_pressed(unit_name: String) -> void:
	Hanja.selected_unit_name = unit_name
	get_tree().change_scene_to_file(SELECTION_SCREEN_PATH)


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(SELECTION_SCREEN_PATH)


func _on_add_json_button_pressed() -> void:
	get_tree().change_scene_to_file(JSON_ADD_SCREEN_PATH)
