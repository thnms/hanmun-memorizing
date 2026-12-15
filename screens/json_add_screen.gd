extends Control

const UNIT_SELECTION_SCREEN_PATH := "res://screens/unit_selection_screen.tscn"

@onready var title_label: Label = $Margin/VBox/TopBar/TitleLabel
@onready var unit_name_input: LineEdit = $Margin/VBox/UnitNameInput
@onready var json_input: TextEdit = $Margin/VBox/JsonInput
@onready var status_label: Label = $Margin/VBox/StatusLabel
@onready var delete_button: Button = $Margin/VBox/ButtonRow/DeleteButton

var units: Array[Dictionary] = []
var original_unit_name: String = ""
var _confirm_delete: bool = false


func _ready() -> void:
	units = Hanja.load_units_with_all()
	status_label.text = ""
	original_unit_name = Hanja.editing_unit_name
	Hanja.editing_unit_name = ""

	if not original_unit_name.is_empty():
		title_label.text = "단원 수정"
		unit_name_input.text = original_unit_name
		delete_button.visible = true
		_apply_delete_button_style()
		var idx := _find_unit_index(original_unit_name)
		if idx >= 0:
			var arr: Array[Dictionary] = []
			for h in units[idx]["hanjas"]:
				arr.append(h.to_dict())
			json_input.text = JSON.stringify(arr, "  ")
		json_input.grab_focus()
	else:
		title_label.text = "JSON 추가"
		unit_name_input.text = ""
		delete_button.visible = false
		unit_name_input.grab_focus()


func _apply_delete_button_style() -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.99, 0.92, 0.92, 1.0)
	normal.border_color = Color(0.88, 0.45, 0.45, 1.0)
	normal.set_border_width_all(1)
	normal.border_width_bottom = 3
	normal.set_corner_radius_all(12)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 8
	normal.content_margin_bottom = 10
	delete_button.add_theme_stylebox_override("normal", normal)
	delete_button.add_theme_color_override("font_color", Color(0.75, 0.15, 0.15, 1.0))


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(UNIT_SELECTION_SCREEN_PATH)


func _find_unit_index(unit_name: String) -> int:
	for i in range(units.size()):
		if units[i]["name"] == unit_name:
			return i
	return -1


func _on_save_button_pressed() -> void:
	_confirm_delete = false
	delete_button.text = "삭제"

	var target_name := unit_name_input.text.strip_edges()
	if target_name.is_empty():
		status_label.text = "단원 이름을 입력해 주세요."
		return
	if target_name == Hanja.ALL_UNITS_NAME:
		status_label.text = "'%s'은(는) 사용할 수 없는 단원 이름입니다." % Hanja.ALL_UNITS_NAME
		return

	var is_editing := not original_unit_name.is_empty()
	if not is_editing and _find_unit_index(target_name) >= 0:
		status_label.text = "'%s' 단원이 이미 존재합니다." % target_name
		return
	if is_editing and target_name != original_unit_name and _find_unit_index(target_name) >= 0:
		status_label.text = "'%s' 단원이 이미 존재합니다." % target_name
		return

	var parsed := Hanja.from_json(json_input.text)
	if parsed.is_empty():
		status_label.text = "JSON 형식이 올바르지 않거나 추가할 한자가 없습니다."
		return

	if is_editing and target_name != original_unit_name:
		Hanja.delete_unit(original_unit_name)

	Hanja.save_unit(target_name, parsed)
	original_unit_name = target_name
	title_label.text = "단원 수정"
	delete_button.visible = true
	_apply_delete_button_style()
	Hanja.selected_unit_name = target_name
	units = Hanja.load_units_with_all()
	status_label.text = "'%s' %d개 한자로 저장됨" % [target_name, parsed.size()]


func _on_delete_button_pressed() -> void:
	if original_unit_name.is_empty():
		return
	if Hanja.has_builtin_unit(original_unit_name) and not Hanja.has_user_unit(original_unit_name):
		status_label.text = "기본 내장 단원은 삭제할 수 없습니다."
		return
	if not _confirm_delete:
		_confirm_delete = true
		delete_button.text = "정말 삭제?"
		status_label.text = "한 번 더 누르면 '%s' 단원이 삭제됩니다." % original_unit_name
		return

	Hanja.delete_unit(original_unit_name)
	if Hanja.selected_unit_name == original_unit_name:
		Hanja.selected_unit_name = Hanja.ALL_UNITS_NAME
	get_tree().change_scene_to_file(UNIT_SELECTION_SCREEN_PATH)
