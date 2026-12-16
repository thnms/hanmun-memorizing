extends Node2D

## 퀴즈의 목록을 자동으로 재생하고 완료 시 퀴즈 완료 화면으로 전환합니다.

const WRITING_QUIZ = preload("uid://cg1bslrobgajf")
const QUIZ_COMPLETE_SCREEN = preload("uid://dwv802te2x4sn")
const READING_QUIZ = preload("uid://dqer8xt3rqrpj")
@onready var SELECTION_SCREEN = load("uid://dcco4oojvbp64") # 순환 참조

@onready var complete_popup: Control = $CompletePopup
@onready var progress_bar: ProgressBar = $HUDLayer/TopProgress/ProgressBar
@onready var progress_label: Label = $HUDLayer/TopProgress/ProgressLabel

const TOP_HUD_HEIGHT := 36.0

## 퀴즈의 목록. QuizInfo의 배열입니다.
var quizes: Array[QuizInfo]
## 퀴즈 결과의 배열.
var quiz_history: Array[QuizResult]
## 퀴즈 시작으로부터 경과한 시간을 초 단위로 나타낸 숫자
var elasped: float

enum QuizType {
	WRITING,
	READING
}

class QuizInfo:
	var quiz_type: QuizType = QuizType.WRITING
	var hanja: Hanja = Hanja.new()

class QuizResult:
	var accuracy: Enums.AccuracyLevel

var _current_idx: int = -1
var _current_quiz_scene = null

func _ready() -> void:
	if len(quizes) < 1:
		assert(false, "퀴즈 화면에는 퀴즈가 적어도 1개 이상 있어야 합니다.")
		return

	progress_bar.max_value = quizes.size()
	progress_bar.value = 1
	apply_quiz_scene(quizes[0])
	get_viewport().size_changed.connect(_size_updated)
	_size_updated()
	_current_idx = 0


func _process(delta: float) -> void:
	if  _current_idx >= 0:
		elasped += delta


func _size_updated() -> void:
	var size := get_viewport_rect().size
	if _current_quiz_scene:
		if 'position' in _current_quiz_scene:
			_current_quiz_scene.position = Vector2(0, TOP_HUD_HEIGHT)
		if 'size' in _current_quiz_scene:
			_current_quiz_scene.size = Vector2(size.x, maxf(0.0, size.y - TOP_HUD_HEIGHT))
	complete_popup.size.x = size.x
	complete_popup.position.y = size.y


func _update_progress() -> void:
	var current_num := _current_idx + 1
	progress_label.text = "%d / %d" % [current_num, quizes.size()]
	var tween := create_tween()
	tween.tween_property(progress_bar, "value", float(current_num), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## [QuizInfo]에 따라 화면에 적용함.
func apply_quiz_scene(quiz: QuizInfo) -> void:
	var quiz_instance
	if quiz.quiz_type == QuizType.WRITING:
		quiz_instance = WRITING_QUIZ.instantiate()
	elif quiz.quiz_type == QuizType.READING:
		quiz_instance = READING_QUIZ.instantiate()
	else:
		push_error("잘못된 quiz_type: %d", quiz.quiz_type)
		return

	add_child(quiz_instance)
	quiz_instance.quiz_hanja = quiz.hanja
	quiz_instance.completed.connect(func():
		var result := QuizResult.new()
		result.accuracy = quiz_instance.accuracy
		quiz_history.append(result)

		complete_popup.move_to_front()
		complete_popup.correct_answer = "%s (%s)" % [quiz.hanja.hanja_string, ", ".join(quiz.hanja.meanings)]
		complete_popup.accuracy = quiz_instance.accuracy
		complete_popup.rise()
	)
	_current_quiz_scene = quiz_instance
	_update_progress()
	_size_updated()


## [member quiz_hanjas]를 이용해 퀴즈를 생성함.
func generate_quiz(quiz_hanjas: Array[Hanja] = [], quiz_types: Array = [QuizType.WRITING, QuizType.READING]) -> void:
	quizes.clear()
	quiz_history.clear()

	for q_type in quiz_types:
		for h in quiz_hanjas:
			var qi = QuizInfo.new()
			qi.quiz_type = q_type
			qi.hanja = h
			add_quiz(qi)

	quizes.shuffle()


## 퀴즈를 추가함.
func add_quiz(quizi: QuizInfo) -> void:
	quizes.append(quizi)


## 다음 퀴즈로 넘김.
func next_quiz() -> void:
	_current_idx += 1
	if _current_idx >= len(quizes):
		complete_quiz()
		return
	if _current_quiz_scene != null:
		_current_quiz_scene.queue_free()
	apply_quiz_scene(quizes[_current_idx])


## 퀴즈를 완료함. 퀴즈 완료 화면으로 전환함.
func complete_quiz() -> void:
	_current_idx = -1
	var complete_screen = QUIZ_COMPLETE_SCREEN.instantiate()
	complete_screen.score = get_score()
	complete_screen.elasped_time = elasped
	get_tree().change_scene_to_node(complete_screen)


## 100점 만점의 점수를 반환합니다.
func get_score() -> float:
	var score_per_quiz := 100.0 / len(quizes)
	var score := 0.0
	for res in quiz_history:
		match res.accuracy:
			Enums.AccuracyLevel.CORRECT:
				score += score_per_quiz
			Enums.AccuracyLevel.HALF:
				score += score_per_quiz / 2
			# WRONG과 NONE은 점수 없음
	return score


func _on_complete_popup_next_pressed() -> void:
	complete_popup.global_position.y = get_viewport_rect().size.y
	next_quiz()


func _on_exit_button_pressed() -> void:
	get_tree().change_scene_to_packed(SELECTION_SCREEN)
