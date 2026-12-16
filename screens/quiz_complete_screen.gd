extends Node2D

@onready var score_label: Label = $CanvasLayer/Margin/MainVBox/SummaryPanelContainer/AccuracyPanel/VBoxContainer/ValueLabel
@onready var time_label: Label = $CanvasLayer/Margin/MainVBox/SummaryPanelContainer/TimePanel/VBoxContainer/ValueLabel

## 100점 만점
@export var score: float
## 초 단위
@export var elasped_time: float

var _selection_screen = load("uid://dcco4oojvbp64")

func _ready() -> void:
	score_label.text = "%.2f%%" % score
	time_label.text = "%.2f초" % elasped_time


func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_packed(_selection_screen)
