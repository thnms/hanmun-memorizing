@tool
extends Control

signal next_pressed

@onready var title: RichTextLabel = $CompleteBackground/Title
@onready var next_button: Button = $CompleteBackground/NextButton
@onready var complete_background: Panel = $CompleteBackground

const AccuracyLevel = Enums.AccuracyLevel

@export var correct_answer: String = ""

@export var accuracy: AccuracyLevel = AccuracyLevel.NONE:
	set(new_a):
		accuracy = new_a
		_accuracy_updated()


func _accuracy_updated() -> void:
	if accuracy == AccuracyLevel.CORRECT:
		complete_background.get_theme_stylebox("panel").bg_color = Color.GREEN
		title.text = "[img=32x32]res://icons/good.png[/img]  정답입니다!"
	elif accuracy == AccuracyLevel.HALF:
		complete_background.get_theme_stylebox("panel").bg_color = Color.YELLOW
		title.text = "[img=32x32]res://icons/half.png[/img]  [color=black]근접했습니다![/color]"
	elif accuracy == AccuracyLevel.WRONG:
		complete_background.get_theme_stylebox("panel").bg_color = Color.RED
		var msg := "[img=32x32]res://icons/bad.png[/img]  오답입니다"
		if not correct_answer.is_empty():
			msg += "\n정답: %s" % correct_answer
		title.text = msg
	else:
		complete_background.get_theme_stylebox("panel").bg_color = Color.BLACK
		var msg := "[img=32x32]res://icons/what.png[/img]  답이 도난당했다고 하네요"
		if not correct_answer.is_empty():
			msg += "\n정답: %s" % correct_answer
		title.text = msg


func rise() -> void:
	var tween = create_tween()
	tween.tween_property(self, "position:y", position.y - size.y, 0.05)


func _on_next_button_pressed() -> void:
	next_pressed.emit()
