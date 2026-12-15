extends Control

const AccuracyLevel = Enums.AccuracyLevel

signal completed

@onready var instruction_label: Label = $Margin/MainVBox/InstructionMargin/InstructionLabel
@onready var drawable_panel: Panel = $Margin/MainVBox/DrawingArea/DrawablePanel

@export var quiz_hanja: Hanja = Hanja.new("一", ["한 일"]):
	set(new_v):
		quiz_hanja = new_v
		update_instruction()
@export var instruction_format: String = "%s을(를) 아래에 쓰시오."

var accuracy: AccuracyLevel = AccuracyLevel.NONE
var _completed: bool = false

func _ready() -> void:
	update_instruction()


func update_instruction() -> void:
	if not instruction_label:
		return
	instruction_label.text = instruction_format % quiz_hanja.meanings[0]


func check_accuracy() -> void:
	var hd = HanjaDetector.new()
	add_child(hd)
	hd.detect_array(drawable_panel.drawn_wheaks)
	var hanjas: Array[Hanja] = await hd.detect_completed
	remove_child(hd)

	var idx = hanjas.find_custom(func(h):
		return not h.hanja_string.is_empty() and h.hanja_string == quiz_hanja.hanja_string
	)
	if hanjas.is_empty():
		accuracy = AccuracyLevel.NONE
	elif idx < 0:
		accuracy = AccuracyLevel.WRONG
	elif idx < 3:
		accuracy = AccuracyLevel.CORRECT
	elif idx < 5:
		accuracy = AccuracyLevel.HALF
	else:
		accuracy = AccuracyLevel.WRONG


func _on_clear_button_pressed() -> void:
	if _completed:
		return
	drawable_panel.clear()


func _on_complete_button_pressed() -> void:
	if _completed:
		return
	_completed = true
	await check_accuracy()
	completed.emit()
