class_name Hanja extends Node

const USER_HANJA_PATH := "user://hanjas.json"
const DEFAULT_HANJA_PATH := "res://data/hanjas.json"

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


func to_dict() -> Dictionary:
	return {
		"hanja": hanja_string,
		"meanings": meanings.duplicate()
	}


func _init(hanja_s: String = "", meanins: Array[String] = []):
	hanja_string = hanja_s
	meanings = meanins
