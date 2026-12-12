@tool
extends Control

signal pressed

enum IconType {
	NONE,
	WRITING,
	READING,
	ALL
}

@onready var collision_shape_2d: CollisionShape2D = $Area2D/CollisionShape2D
@onready var area_2d: Area2D = $Area2D
@onready var label: Label = $Label

@export var radius: float = 50:
	set(new_r):
		radius = new_r
		_radius_update()
@export var button_color: Color = Color("#009632"):
	set(new_c):
		button_color = new_c
		queue_redraw()
@export var label_text: String = "":
	set(new_t):
		label_text = new_t
		_update_label()
@export var icon_type: IconType = IconType.NONE:
	set(new_i):
		icon_type = new_i
		queue_redraw()
@export var click_with: MouseButton = MouseButton.MOUSE_BUTTON_LEFT

var _mouse_in: bool = false
var _focus_in: bool = false

func _ready() -> void:
	_update_label()
	queue_redraw()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		size = Vector2(radius*2, radius*2)


func _draw() -> void:
	var is_hovered = _mouse_in or _focus_in
	var pos = Vector2(radius, radius)
	var top_offset = Vector2(0, -(radius * 0.1)) if not is_hovered else Vector2.ZERO

	draw_circle(pos, radius, button_color.darkened(0.2))
	if not is_hovered:
		draw_circle(pos + top_offset, radius, button_color)

	_draw_icon(pos + top_offset)


func _draw_icon(center: Vector2) -> void:
	if icon_type == IconType.NONE:
		return

	var icon_center := center + Vector2(0, -radius * 0.22)
	var s := radius * 0.28
	var color := Color.WHITE

	if icon_type == IconType.WRITING:
		# 연필 아이콘 (대각선 몸통 + 촉)
		var tip := icon_center + Vector2(-s * 0.85, s * 0.85)
		var tail := icon_center + Vector2(s * 0.85, -s * 0.85)
		draw_line(tip + Vector2(s * 0.35, -s * 0.35), tail, color, max(3.0, radius * 0.09), true)
		draw_polygon(
			PackedVector2Array([
				tip,
				tip + Vector2(s * 0.5, -s * 0.15),
				tip + Vector2(s * 0.15, -s * 0.5)
			]),
			PackedColorArray([color, color, color])
		)
	elif icon_type == IconType.READING:
		# 책 아이콘 (좌우 펼쳐진 페이지)
		var left_page := PackedVector2Array([
			icon_center + Vector2(0, -s * 0.55),
			icon_center + Vector2(-s * 1.05, -s * 0.75),
			icon_center + Vector2(-s * 1.05, s * 0.65),
			icon_center + Vector2(0, s * 0.85)
		])
		var right_page := PackedVector2Array([
			icon_center + Vector2(0, -s * 0.55),
			icon_center + Vector2(s * 1.05, -s * 0.75),
			icon_center + Vector2(s * 1.05, s * 0.65),
			icon_center + Vector2(0, s * 0.85)
		])
		var w: float = max(2.0, radius * 0.05)
		draw_polyline(left_page + PackedVector2Array([left_page[0]]), color, w, true)
		draw_polyline(right_page + PackedVector2Array([right_page[0]]), color, w, true)
	elif icon_type == IconType.ALL:
		# 별 아이콘 (전체 연습)
		var points := PackedVector2Array()
		var colors := PackedColorArray()
		var outer_r := s * 1.1
		var inner_r := s * 0.48
		for idx in range(10):
			var angle := -PI / 2.0 + idx * PI / 5.0
			var r := outer_r if idx % 2 == 0 else inner_r
			points.append(icon_center + Vector2(cos(angle), sin(angle)) * r)
			colors.append(color)
		draw_polygon(points, colors)


func _update_label() -> void:
	if label:
		label.text = label_text


func _radius_update() -> void:
	if not Engine.is_editor_hint():
		size = Vector2(radius*2, radius*2)
		area_2d.position = Vector2(radius, radius)
		if not collision_shape_2d.shape is CircleShape2D:
			collision_shape_2d.shape = CircleShape2D.new()
		collision_shape_2d.shape.radius = radius
	queue_redraw()

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == click_with:
			pressed.emit()
	elif event is InputEventMouseMotion:
		_mouse_in = true
		queue_redraw()


func _on_focus_entered() -> void:
	_focus_in = true
	queue_redraw()


func _on_focus_exited() -> void:
	_focus_in = false
	queue_redraw()


func _on_area_2d_mouse_exited() -> void:
	_mouse_in = false
	queue_redraw()
