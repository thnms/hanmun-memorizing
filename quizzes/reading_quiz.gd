extends Control

const AccuracyLevel = Enums.AccuracyLevel

signal completed

@onready var hanja_label: Label = $Margin/MainVBox/HanjaLabel
@onready var meaning_line_edit: LineEdit = $Margin/MainVBox/MeaningLineEdit

@export var quiz_hanja: Hanja = Hanja.new("一", ["한 일"]):
	set(new_v):
		quiz_hanja = new_v
		update_instruction()

var accuracy: AccuracyLevel = AccuracyLevel.NONE
var _completed: bool = false

func _ready() -> void:
	update_instruction()
	meaning_line_edit.text_submitted.connect(func(_text): _on_complete_button_pressed())
	meaning_line_edit.grab_focus()


func update_instruction() -> void:
	if not hanja_label:
		return
	hanja_label.text = quiz_hanja.hanja_string


func check_accuracy() -> void:
	var answer := meaning_line_edit.text.strip_edges()
	var normalized_answer := answer.replace(" ", "")
	var meaning_correct := false
	for m in quiz_hanja.meanings:
		var trimmed := m.strip_edges()
		if answer == trimmed or (not normalized_answer.is_empty() and normalized_answer == trimmed.replace(" ", "")):
			meaning_correct = true
			break

	accuracy = AccuracyLevel.CORRECT if meaning_correct else AccuracyLevel.WRONG


func _on_complete_button_pressed() -> void:
	if _completed:
		return
	_completed = true
	await check_accuracy()
	completed.emit()
