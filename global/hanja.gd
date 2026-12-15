class_name Hanja extends Node

const USER_HANJA_PATH := "user://hanjas.json"
const DEFAULT_HANJA_PATH := "res://unit_data/hanjas.json"
const DEFAULT_DATA_DIR := "res://unit_data"
const USER_UNITS_DIR := "user://units"
const ALL_UNITS_NAME := "전체 단원"

static var selected_unit_name: String = ALL_UNITS_NAME
static var editing_unit_name: String = ""

@export var hanja_string: String = ""
@export var meanings: Array[String] = []


static func from_string_multiple(s: String) -> Array[Hanja]:
	var h_strings = s.split(";")
	var hanjas: Array[Hanja] = []
	for hs in h_strings:
		var ls = hs.split(',')
		var h = Hanja.new()
		h.hanja_string = ls[0]

		if len(ls) > 1:
			ls = ls.slice(1)
			for mss in ls:
				h.meanings.append(mss.substr(0, mss.length() - 1) + ' ' + mss[mss.length()-1])
		hanjas.append(h)
	return hanjas


static func from_dict(data: Dictionary) -> Hanja:
	var hanja_str := str(data.get("hanja", data.get("hanja_string", ""))).strip_edges()
	var parsed_meanings: Array[String] = []

	var raw_meanings = data.get("meanings", null)
	if raw_meanings is Array:
		for m in raw_meanings:
			var m_str := str(m).strip_edges()
			if not m_str.is_empty():
				parsed_meanings.append(m_str)
	elif data.has("meaning"):
		var single_m := str(data.get("meaning", "")).strip_edges()
		if not single_m.is_empty():
			parsed_meanings.append(single_m)

	if hanja_str.is_empty() or parsed_meanings.is_empty():
		return null
	return Hanja.new(hanja_str, parsed_meanings)


static func from_json(json_string: String) -> Array[Hanja]:
	var json := JSON.new()
	var err := json.parse(json_string)
	if err != OK:
		push_error("JSON 파싱 오류 (line %d): %s" % [json.get_error_line(), json.get_error_message()])
		return []

	var data = json.data
	var items: Array = []
	if data is Array:
		items = data
	elif data is Dictionary:
		if data.has("hanjas") and data["hanjas"] is Array:
			items = data["hanjas"]
		else:
			items = [data]
	else:
		return []

	var result: Array[Hanja] = []
	for item in items:
		if item is Dictionary:
			var h := from_dict(item)
			if h != null:
				result.append(h)
	return result


static func save_list(hanjas: Array[Hanja], path: String = USER_HANJA_PATH) -> Error:
	var arr: Array[Dictionary] = []
	for h in hanjas:
		arr.append(h.to_dict())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(arr, "\t"))
	return OK


static func load_list(path: String = USER_HANJA_PATH) -> Array[Hanja]:
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null:
			var loaded := from_json(file.get_as_text())
			if not loaded.is_empty():
				return loaded
	if path != DEFAULT_HANJA_PATH and FileAccess.file_exists(DEFAULT_HANJA_PATH):
		var default_file := FileAccess.open(DEFAULT_HANJA_PATH, FileAccess.READ)
		if default_file != null:
			return from_json(default_file.get_as_text())
	return []


static func load_unit_from_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var raw_text := file.get_as_text()
	var hanjas := from_json(raw_text)
	if hanjas.is_empty():
		return {}

	var unit_name := path.get_file().get_basename()
	if unit_name == "hanjas":
		unit_name = "기본 단원"

	var json := JSON.new()
	if json.parse(raw_text) == OK and json.data is Dictionary:
		var title := str(json.data.get("title", json.data.get("name", ""))).strip_edges()
		if not title.is_empty():
			unit_name = title

	return {"name": unit_name, "hanjas": hanjas}


static func _sanitize_unit_name(unit_name: String) -> String:
	var clean_name := unit_name.strip_edges()
	return "새 단원" if clean_name.is_empty() else clean_name


static func get_user_unit_path(unit_name: String) -> String:
	var clean_name := _sanitize_unit_name(unit_name)
	var safe_file := clean_name.validate_filename()
	if safe_file.is_empty():
		safe_file = "unit_%d" % clean_name.hash()
	return USER_UNITS_DIR.path_join(safe_file + ".json")


static func save_unit(unit_name: String, hanjas: Array[Hanja]) -> Error:
	DirAccess.make_dir_recursive_absolute(USER_UNITS_DIR)
	var clean_name := _sanitize_unit_name(unit_name)
	var path := get_user_unit_path(clean_name)

	var arr: Array[Dictionary] = []
	for h in hanjas:
		arr.append(h.to_dict())
	var payload := {
		"title": clean_name,
		"hanjas": arr
	}
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(payload, "\t"))
	return OK


static func delete_unit(unit_name: String) -> void:
	var dir := DirAccess.open(USER_UNITS_DIR)
	if dir == null:
		return
	var direct_path := get_user_unit_path(unit_name)
	if FileAccess.file_exists(direct_path):
		DirAccess.remove_absolute(direct_path)
	for f in dir.get_files():
		var f_str := str(f)
		if not f_str.ends_with(".json"):
			continue
		var full_path := USER_UNITS_DIR.path_join(f_str)
		var unit := load_unit_from_file(full_path)
		if not unit.is_empty() and unit["name"] == unit_name:
			DirAccess.remove_absolute(full_path)


static func has_user_unit(unit_name: String) -> bool:
	if FileAccess.file_exists(get_user_unit_path(unit_name)):
		return true
	var dir := DirAccess.open(USER_UNITS_DIR)
	if dir == null:
		return false
	for f in dir.get_files():
		var f_str := str(f)
		if not f_str.ends_with(".json"):
			continue
		var unit := load_unit_from_file(USER_UNITS_DIR.path_join(f_str))
		if not unit.is_empty() and unit["name"] == unit_name:
			return true
	return false


static func has_builtin_unit(unit_name: String) -> bool:
	var dir := DirAccess.open(DEFAULT_DATA_DIR)
	if dir == null:
		return false
	for f in dir.get_files():
		var f_str := str(f)
		if not f_str.ends_with(".json"):
			continue
		var unit := load_unit_from_file(DEFAULT_DATA_DIR.path_join(f_str))
		if not unit.is_empty() and unit["name"] == unit_name:
			return true
	return false


static func load_all_units() -> Array[Dictionary]:
	var unit_map: Dictionary = {}
	var unit_order: Array[String] = []

	for dir_path in [DEFAULT_DATA_DIR, USER_UNITS_DIR]:
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		var files := Array(dir.get_files())
		files.sort()
		for f in files:
			if not str(f).ends_with(".json"):
				continue
			var unit := load_unit_from_file(dir_path.path_join(str(f)))
			if unit.is_empty():
				continue
			var u_name: String = unit["name"]
			if not unit_map.has(u_name):
				unit_order.append(u_name)
			unit_map[u_name] = unit["hanjas"]

	var units: Array[Dictionary] = []
	for u_name in unit_order:
		units.append({"name": u_name, "hanjas": unit_map[u_name]})
	return units


static func load_units_with_all() -> Array[Dictionary]:
	var loaded_units := load_all_units()
	if loaded_units.is_empty():
		loaded_units = [{"name": "기본 단원", "hanjas": load_list()}]

	var all_hanjas: Array[Hanja] = []
	var seen_hanjas: Dictionary = {}
	for u in loaded_units:
		for h in u["hanjas"]:
			if not seen_hanjas.has(h.hanja_string):
				seen_hanjas[h.hanja_string] = true
				all_hanjas.append(h)

	var result: Array[Dictionary] = [{"name": ALL_UNITS_NAME, "hanjas": all_hanjas}]
	result.append_array(loaded_units)
	return result


func to_dict() -> Dictionary:
	return {
		"hanja": hanja_string,
		"meanings": meanings.duplicate()
	}


func _init(hanja_s: String = "", meanins: Array[String] = []):
	hanja_string = hanja_s
	meanings = meanins
