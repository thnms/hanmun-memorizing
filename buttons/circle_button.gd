@tool
extends Control

signal pressed

@onready var collision_shape_2d: CollisionShape2D = $Area2D/CollisionShape2D
@onready var area_2d: Area2D = $Area2D

@export var radius: float = 50:
	set(new_r):
		radius = new_r
		_radius_update()
@export var button_color: Color = Color("#009632"):
	set(new_c):
		button_color = new_c
		queue_redraw()
@export var click_with: MouseButton = MouseButton.MOUSE_BUTTON_LEFT

var _mouse_in: bool = false
var _focus_in: bool = false

func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		size = Vector2(radius*2, radius*2)


func _draw() -> void:
	var is_hovered = _mouse_in or _focus_in
	var pos = Vector2(radius, radius)

	draw_circle(pos, radius, button_color.darkened(0.2))
	if not is_hovered:
		var top_offset = Vector2(0, -(radius * 0.1)) if not is_hovered else Vector2.ZERO
		draw_circle(pos+top_offset, radius, button_color)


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
