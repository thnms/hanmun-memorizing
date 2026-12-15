extends Control

const UNIT_SELECTION_SCREEN_PATH := "res://screens/unit_selection_screen.tscn"

@onready var unit_name_input: LineEdit = $Margin/VBox/UnitNameInput
@onready var json_input: TextEdit = $Margin/VBox/JsonInput
@onready var status_label: Label = $Margin/VBox/StatusLabel

var units: Array[Dictionary] = []


func _ready() -> void:
	units = Hanja.load_units_with_all()
	status_label.text = ""
	if Hanja.selected_unit_name != Hanja.ALL_UNITS_NAME:
		unit_name_input.text = Hanja.selected_unit_name
		json_input.grab_focus()
	else:
		unit_name_input.grab_focus()


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(UNIT_SELECTION_SCREEN_PATH)


func _get_target_unit_name() -> String:
	var entered := unit_name_input.text.strip_edges()
	if not entered.is_empty() and entered != Hanja.ALL_UNITS_NAME:
		return entered
	if not Hanja.selected_unit_name.is_empty() and Hanja.selected_unit_name != Hanja.ALL_UNITS_NAME:
		return Hanja.selected_unit_name
	return "새 단원"


func _find_unit_index(unit_name: String) -> int:
	for i in range(units.size()):
		if units[i]["name"] == unit_name:
			return i
	return -1


func _parse_input() -> Array[Hanja]:
	var parsed := Hanja.from_json(json_input.text)
	if parsed.is_empty():
		status_label.text = "JSON 형식이 올바르지 않거나 추가할 한자가 없습니다."
	return parsed


func _on_append_button_pressed() -> void:
	var parsed := _parse_input()
	if parsed.is_empty():
		return
	var target_name := _get_target_unit_name()
	var idx := _find_unit_index(target_name)
	var updated_list: Array[Hanja] = []
	if idx >= 0:
		updated_list.append_array(units[idx]["hanjas"])
	updated_list.append_array(parsed)
	Hanja.save_unit(target_name, updated_list)
	Hanja.selected_unit_name = target_name
	units = Hanja.load_units_with_all()
	status_label.text = "'%s'에 %d개 추가됨 (총 %d개)" % [target_name, parsed.size(), updated_list.size()]


func _on_replace_button_pressed() -> void:
	var parsed := _parse_input()
	if parsed.is_empty():
		return
	var target_name := _get_target_unit_name()
	Hanja.save_unit(target_name, parsed)
	Hanja.selected_unit_name = target_name
	units = Hanja.load_units_with_all()
	status_label.text = "'%s' %d개 한자로 저장됨" % [target_name, parsed.size()]
