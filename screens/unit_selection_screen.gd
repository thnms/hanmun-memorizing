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

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 56)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _create_card_style(is_selected))

		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 4)
		card.add_child(row)

		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.add_theme_font_size_override("font_size", 18)
		btn.text = ("✓  %s (%d자)" if is_selected else "%s (%d자)") % [u_name, u_hanjas.size()]
		_apply_inner_button_style(btn, 10.0, 6.0)
		btn.pressed.connect(_on_unit_button_pressed.bind(u_name))
		row.add_child(btn)

		if u_name != Hanja.ALL_UNITS_NAME:
			var edit_btn := Button.new()
			edit_btn.custom_minimum_size = Vector2(46, 0)
			edit_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			edit_btn.tooltip_text = "단원 수정"
			_apply_inner_button_style(edit_btn, 0.0, 0.0)
			edit_btn.draw.connect(_draw_pen_icon.bind(edit_btn))
			edit_btn.pressed.connect(_on_edit_unit_pressed.bind(u_name))
			row.add_child(edit_btn)

		unit_list.add_child(card)


func _create_card_style(is_selected: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.91, 0.95, 1.0, 1.0) if is_selected else Color(0.96, 0.965, 0.975, 1.0)
	style.border_color = Color(0.118, 0.533, 0.898, 1.0) if is_selected else Color(0.82, 0.84, 0.88, 1.0)
	style.set_border_width_all(2 if is_selected else 1)
	style.border_width_bottom = 3
	style.set_corner_radius_all(12)
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 4
	style.content_margin_bottom = 6
	return style


func _apply_inner_button_style(btn: Button, left_margin: float, right_margin: float) -> void:
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = left_margin
	empty.content_margin_right = right_margin

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.0, 0.0, 0.0, 0.05)
	hover.set_corner_radius_all(8)
	hover.content_margin_left = left_margin
	hover.content_margin_right = right_margin

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color(0.0, 0.0, 0.0, 0.1)
	pressed.set_corner_radius_all(8)
	pressed.content_margin_left = left_margin
	pressed.content_margin_right = right_margin

	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", empty)


func _draw_pen_icon(btn: Button) -> void:
	var center := btn.size * 0.5
	var s := 12.0
	var color := Color(0.16, 0.19, 0.24, 1.0)
	var tip := center + Vector2(-s * 0.85, s * 0.85)
	var tail := center + Vector2(s * 0.85, -s * 0.85)
	btn.draw_line(tip + Vector2(s * 0.35, -s * 0.35), tail, color, 5.5, true)
	btn.draw_polygon(
		PackedVector2Array([
			tip,
			tip + Vector2(s * 0.58, -s * 0.18),
			tip + Vector2(s * 0.18, -s * 0.58)
		]),
		PackedColorArray([color, color, color])
	)


func _on_unit_button_pressed(unit_name: String) -> void:
	Hanja.selected_unit_name = unit_name
	get_tree().change_scene_to_file(SELECTION_SCREEN_PATH)


func _on_edit_unit_pressed(unit_name: String) -> void:
	Hanja.editing_unit_name = unit_name
	get_tree().change_scene_to_file(JSON_ADD_SCREEN_PATH)


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(SELECTION_SCREEN_PATH)


func _on_add_json_button_pressed() -> void:
	Hanja.editing_unit_name = ""
	get_tree().change_scene_to_file(JSON_ADD_SCREEN_PATH)
