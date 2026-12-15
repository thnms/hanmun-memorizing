extends Panel

const some_map = {true: MouseButton.MOUSE_BUTTON_LEFT, false: MouseButton.MOUSE_BUTTON_RIGHT}

@export var draw_by_lmb: bool = true
@export var pen_size: float = 10

var mouse_pressing: bool = false
var m_entering: bool = false
var drawn_wheaks: Array[PackedVector2Array] = []

var _recent_pos: Vector2 = Vector2(-1, -1)
var _wheak_tmp: PackedVector2Array = []

func _process(delta: float) -> void:
	mouse_pressing = Input.is_mouse_button_pressed(some_map[draw_by_lmb])


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		event = event as InputEventMouseMotion # 자동완성
		if not mouse_pressing:
			return
		if not event.relative:
			return
		if not m_entering:
			return
		if not Input.is_mouse_button_pressed(some_map[draw_by_lmb]):
			mouse_pressing = false
			return

		var current_pos = get_local_mouse_position()
		_wheak_tmp.append(current_pos)
		queue_redraw()
		_recent_pos = current_pos
	elif event is InputEventMouseButton:
		if not m_entering:
			return
		if event.button_index == some_map[draw_by_lmb]:
			if event.pressed:
				mouse_pressing = true
			else:
				mouse_pressing = false
				drawn_wheaks.append(_wheak_tmp)
				_recent_pos = Vector2(-1, -1)
				_wheak_tmp = []


func _draw():
	for wheak in drawn_wheaks:
		_draw_stroke(wheak)
	_draw_stroke(_wheak_tmp)


func _draw_stroke(wheak: PackedVector2Array) -> void:
	if wheak.is_empty():
		return
	var cap_radius := pen_size * 0.5
	draw_circle(wheak[0], cap_radius, Color.BLACK, true, -1.0, true)
	if wheak.size() == 1:
		return
	draw_polyline(wheak, Color.BLACK, pen_size, true)
	draw_circle(wheak[wheak.size() - 1], cap_radius, Color.BLACK, true, -1.0, true)


func clear() -> void:
	drawn_wheaks.clear()
	_wheak_tmp = []
	_recent_pos = Vector2(-1, -1)
	mouse_pressing = false
	queue_redraw()


func _on_mouse_entered() -> void:
	m_entering = true


func _on_mouse_exited() -> void:
	m_entering = false
	if _wheak_tmp:
		drawn_wheaks.append(_wheak_tmp)
		_recent_pos = Vector2(-1, -1)
		_wheak_tmp = []
